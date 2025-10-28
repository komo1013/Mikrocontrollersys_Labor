@********************************************************************************************************
@                                               uC/OS-II
@                                         The Real-Time Kernel
@
@                                           ARM Generic Port
@                                             GCC Compiler
@
@ File    : OS_CPU_A.ASM
@
@ AN-1011 Rev D. IAR compiler version ported to GCC and modified to use load/store multiple.
@ NOTE: this file contains only source relevent to uCOS-II v2.52 (book source).
@
@********************************************************************************************************

@********************************************************************************************************
@                                         EXTERNAL DECLARATIONS
@********************************************************************************************************

            .extern  OSRunning
            .extern  OSPrioCur
            .extern  OSPrioHighRdy
            .extern  OSTCBCur
            .extern  OSTCBHighRdy
            .extern  OSIntNesting
            .extern  OSIntExit
            .extern  OSTaskSwHook
            .extern  OS_CPU_IRQ_ISR_Handler
            .extern  OS_CPU_FIQ_ISR_Handler

@********************************************************************************************************
@                                          PUBLIC DECLARATIONS
@********************************************************************************************************

            .global  CPSR_Read
            .global  OS_CPU_SR_Save
            .global  OS_CPU_SR_Restore
            .global  OSStartHighRdy               
            .global  OSCtxSw
            .global  OSIntCtxSw
            .global  OS_CPU_IRQ_ISR
            .global  OS_CPU_FIQ_ISR

@********************************************************************************************************
@                                          PARAMETERS
@********************************************************************************************************

        .equ    Mode_USR,       0x10
        .equ    Mode_FIQ,       0x11
        .equ    Mode_IRQ,       0x12
        .equ    Mode_SVC,       0x13
        .equ    Mode_ABT,       0x17
        .equ    Mode_UND,       0x1B
        .equ    Mode_SYS,       0x1F

        .equ    I_Bit,          0x80    /* when I bit is set, IRQ is disabled */
        .equ    F_Bit,          0x40    /* when F bit is set, FIQ is disabled */

@*********************************************************************************************************
@                                   CRITICAL SECTION METHOD 3 FUNCTION
@
@ Description: Disable/Enable interrupts by preserving the state of interrupts.  Generally speaking you
@              would store the state of the interrupt disable flag in the local variable 'cpu_sr' and then
@              disable interrupts.  'cpu_sr' is allocated in all of uC/OS-II's functions that need to 
@              disable interrupts.  You would restore the interrupt disable state by copying back 'cpu_sr'
@              into the CPU's status register.
@
@ Prototypes :     OS_CPU_SR  OS_CPU_SR_Save(void);
@                  void       OS_CPU_SR_Restore(OS_CPU_SR cpu_sr);
@
@
@ Note(s)    : 1) These functions are used in general like this:
@
@                 void Task (void *p_arg)
@                 {
@                 #if OS_CRITICAL_METHOD == 3          /* Allocate storage for CPU status register */
@                     OS_CPU_SR  cpu_sr;
@                 #endif
@
@                          :
@                          :
@                     OS_ENTER_CRITICAL();             /* cpu_sr = OS_CPU_SaveSR();                */
@                          :
@                          :
@                     OS_EXIT_CRITICAL();              /* OS_CPU_RestoreSR(cpu_sr);                */
@                          :
@                          :
@                 }
@
@              2) OS_CPU_SR_Save() is implemented as recommended by Atmel's application note:
@
@                    "Disabling Interrupts at Processor Level"
@
@                 p328 of the ARM System Developers Guide has the first three asm statements and
@                 does not use the check.
@
@                 NOTE: the flags can ONLY be modified by a priviledged mode, so if you accidentally
@                 call this function from user-mode, the processor will lock up (in the loop check).
@
@*********************************************************************************************************

        .text
        .arm
	.align	2
	.func	OS_CPU_SR_Save

OS_CPU_SR_Save:
        MRS     R0,CPSR                     @ Set IRQ and FIQ bits in CPSR to disable all interrupts
        ORR     R1,R0,#I_Bit|F_Bit
        MSR     CPSR_c,R1

        @ Interrupt disable check: 
        @
        @ This is a slight variation on the Atmel app note code,
        @ as it checks that both FIQ and IRQ disable bits get set.

        MRS     R1,CPSR                     @ Confirm that CPSR contains the proper interrupt disable flags
        AND     R1,R1,#I_Bit|F_Bit
        CMP     R1,#I_Bit|F_Bit
        BNE     OS_CPU_SR_Save              @ Not properly disabled (try again)

        MOV     PC,LR                       @ Disabled, return the original CPSR contents in R0
	.endfunc

        .text
        .arm
	.align	2
	.func	OS_CPU_SR_Restore

OS_CPU_SR_Restore:
        MSR     CPSR_c,R0
        MOV     PC,LR
	.endfunc

@*********************************************************************************************************
@                                          START MULTITASKING
@                                       void OSStartHighRdy(void)
@
@ Note(s) : 1) OSStartHighRdy() MUST:
@              a) Call OSTaskSwHook() then,
@              b) Set OSRunning to TRUE,
@              c) Switch to the highest priority task.
@*********************************************************************************************************

        .text
        .arm
	.align	2
	.func	OSStartHighRdy

OSStartHighRdy:
        MSR     CPSR_cxsf, #Mode_SYS|I_Bit|F_Bit  @ Switch to SYS mode with IRQ and FIQ disabled
        
        BL      OSTaskSwHook                      @ OSTaskSwHook();

        LDR     R4, OS_Running_Addr               @ OSRunning = TRUE
        MOV     R5, #1
        STRB    R5, [R4]

                                                  @ SWITCH TO HIGHEST PRIORITY TASK
        LDR     R4, OS_TCBHighRdy_Addr            @    Get highest priority task TCB address
        LDR     R4, [R4]                          @    get stack pointer
        LDR     SP, [R4]                          @    switch to the new stack

        LDR     R4,  [SP], #4                     @    pop new task's CPSR
        MSR     CPSR_cxsf,R4
        LDMFD   SP!, {R0-R12, LR, PC}             @    pop new task's context
	.endfunc

@*********************************************************************************************************
@                         PERFORM A CONTEXT SWITCH (From task level) - OSCtxSw()
@
@ Note(s) : 1) OSCtxSw() is called in SYS mode with BOTH FIQ and IRQ interrupts DISABLED
@
@           2) The pseudo-code for OSCtxSw() is:
@              a) Save the current task's context onto the current task's stack
@              b) OSTCBCur->OSTCBStkPtr = SP;
@              c) OSTaskSwHook();
@              d) OSPrioCur             = OSPrioHighRdy;
@              e) OSTCBCur              = OSTCBHighRdy;
@              f) SP                    = OSTCBHighRdy->OSTCBStkPtr;
@              g) Restore the new task's context from the new task's stack
@              h) Return to new task's code
@
@           3) Upon entry: 
@              OSTCBCur      points to the OS_TCB of the task to suspend
@              OSTCBHighRdy  points to the OS_TCB of the task to resume
@*********************************************************************************************************

        .text
        .arm
	.align	2
	.func	OSCtxSw

OSCtxSw:
                                        @ SAVE CURRENT TASK'S CONTEXT
        STMFD   SP!, {LR}               @     PC/Return address
        STMFD   SP!, {R0-R12, LR}       @     Remaining registers
        MRS     R4,  CPSR               @     CPSR
        STMFD   SP!, {R4}
        
        LDR     R4, OS_TCBCur_Addr      @ OSTCBCur->OSTCBStkPtr = SP;
        LDR     R5, [R4]
        STR     SP, [R5]

        BL      OSTaskSwHook            @ OSTaskSwHook();

        LDR     R4, OS_PrioCur_Addr     @ OSPrioCur = OSPrioHighRdy
        LDR     R5, OS_PrioHighRdy_Addr
        LDRB    R6, [R5]
        STRB    R6, [R4]
        
        LDR     R4, OS_TCBCur_Addr      @ OSTCBCur  = OSTCBHighRdy;
        LDR     R6, OS_TCBHighRdy_Addr
        LDR     R6, [R6]
        STR     R6, [R4]

        LDR     SP, [R6]                @ SP = OSTCBHighRdy->OSTCBStkPtr;

                                        @ RESTORE NEW TASK'S CONTEXT
        LDMFD   SP!, {R4}               @    pop new task's CPSR
        MSR     CPSR_cxsf, R4
        LDMFD   SP!, {R0-R12, LR, PC}   @    pop new task's context
	.endfunc
	
@*********************************************************************************************************
@                   PERFORM A CONTEXT SWITCH (From interrupt level) - OSIntCtxSw()
@
@ Note(s) : 1) OSIntCtxSw() is called in SYS mode with BOTH FIQ and IRQ interrupts DISABLED
@
@           2) The pseudo-code for OSCtxSw() is:
@              a) OSTaskSwHook();
@              b) OSPrioCur             = OSPrioHighRdy;
@              c) OSTCBCur              = OSTCBHighRdy;
@              d) SP                    = OSTCBHighRdy->OSTCBStkPtr;
@              e) Restore the new task's context from the new task's stack
@              f) Return to new task's code
@
@           3) Upon entry: 
@              OSTCBCur      points to the OS_TCB of the task to suspend
@              OSTCBHighRdy  points to the OS_TCB of the task to resume
@*********************************************************************************************************

        .text
        .arm
	.align	2
	.func	OSIntCtxSw

OSIntCtxSw:
        BL      OSTaskSwHook            @ OSTaskSwHook();

        LDR     R4,OS_PrioCur_Addr      @ OSPrioCur = OSPrioHighRdy
        LDR     R5,OS_PrioHighRdy_Addr
        LDRB    R6,[R5]
        STRB    R6,[R4]
        
        LDR     R4,OS_TCBCur_Addr       @ OSTCBCur  = OSTCBHighRdy;
        LDR     R6,OS_TCBHighRdy_Addr
        LDR     R6,[R6]
        STR     R6,[R4]

        LDR     SP,[R6]                 @ SP = OSTCBHighRdy->OSTCBStkPtr;

                                        @ RESTORE NEW TASK'S CONTEXT
        LDMFD   SP!, {R4}               @    pop new task's CPSR
        MSR     CPSR_cxsf, R4
        LDMFD   SP!, {R0-R12, LR, PC}   @    pop new task's context
	.endfunc
	
@*********************************************************************************************************
@                                      IRQ Interrupt Service Routine
@ 
@ Note(s) : 1) When IRQ ISR is entered;
@                - SPSR_irq contains the task CPSR
@                - LR_irq contains the task program counter (PC)
@                - SP is the IRQ stack-pointer, not the tasks
@ 
@           2) The contents of the work registers are selected such that context save to the task stack
@              is minimized by using the minimum number of load/store multiple instructions, eg., 
@              SPSR is stored in r0 so that it gets placed at the lowest memory address on the stack.
@
@*********************************************************************************************************

        .text
        .arm
	.align	2
	.func	OS_CPU_IRQ_ISR

OS_CPU_IRQ_ISR:
  
  	STMFD   SP!, {R0-R2}                   @ PUSH WORKING REGISTERS ONTO IRQ STACK
        
        MRS     R0, SPSR                       @ Copy SPSR (i.e. interrupted task's CPSR) to R0
        
        MOV     R1, SP                         @ Save   IRQ stack pointer
        
        ADD     SP, SP, #12                    @ Adjust IRQ stack pointer 
        
        SUB     R2, LR, #4                     @ Adjust PC for return address to task

        MSR     CPSR_c, #Mode_SYS|I_Bit|F_Bit  @ Change to SYS mode

                                               @ SAVE TASK'S CONTEXT ONTO TASK'S STACK
        STMFD   SP!, {R2}                      @    Push task's PC 
        STMFD   SP!, {R3-R12, LR}              @    Push task's LR and R12-R3
        LDMFD   R1,  {R2-R4}                   @    Restore task's R2-R0 from IRQ stack into R4-R2
        STMFD   SP!, {R0, R2-R4}               @    Push task's R2-R0 (in R4-R2) and SPSR (in R0)
                        
                                               @ HANDLE NESTING COUNTER
        LDR     R0, OS_IntNesting_Addr         @ OSIntNesting++;
        LDRB    R1, [R0]
        ADD     R1, R1,#1
        STRB    R1, [R0]

        CMP     R1, #1                         @ if (OSIntNesting == 1) {
        BNE     OS_CPU_IRQ_ISR_1

        LDR     R4, OS_TCBCur_Addr             @     OSTCBCur->OSTCBStkPtr = SP
        LDR     R5, [R4]
        STR     SP, [R5]                       @ }

OS_CPU_IRQ_ISR_1:
	@
	@ Nested IRQ Handling:
	@
        @ Now that the task context has been saved, read from the VIC to get the handler address. The
        @ read also triggers the VIC priority logic to only allow higher-priority IRQs to interrupt
        @ (allowing the current interrupt source to be cleared in the handler routine).
        @
        LDR     R4, VICVectAddr
        LDR     R5, [R4]

        MSR     CPSR_c, #Mode_SYS              @ Enable interrupts (both IRQ and FIQ)

	MOV     LR, PC                         @ Call the VIC-supplied handler
	MOV     PC, R5
        
        MSR     CPSR_c, #Mode_SYS|I_Bit|F_Bit  @ Disable interrupts
        
        LDR     R4, VICVectAddr                @ Acknowledge the VIC (VICVectAddr = 0)
	MOV     R0, #0         
	STR     R0, [R4]
        
        BL      OSIntExit                      @ OSIntExit();
                
                                               @ RESTORE TASK'S CONTEXT and RETURN TO TASK
        LDMFD   SP!, {R4}                      @    pop new task's CPSR
        MSR     CPSR_cxsf, R4
        LDMFD   SP!, {R0-R12, LR, PC}          @    pop new task's context
	.endfunc
	
@*********************************************************************************************************
@                                      FIQ Interrupt Service Routine
@ 
@ Note(s) : 1) When FIQ ISR is entered;
@                - SPSR_fiq contains the task CPSR
@                - LR_fiq contains the task program counter (PC)
@                - SP is the FIQ stack-pointer, not the tasks
@ 
@           2) The contents of the work registers are selected such that context save to the task stack
@              is minimized by using the minimum number of load/store multiple instructions, eg., 
@              SPSR is stored in r0 so that it gets placed at the lowest memory address on the stack.
@
@*********************************************************************************************************

        .text
        .arm
	.align	2
	.func	OS_CPU_FIQ_ISR

OS_CPU_FIQ_ISR:
                                        
  	STMFD   SP!, {R0-R2}                   @ PUSH WORKING REGISTERS ONTO IRQ STACK
        
        MRS     R0, SPSR                       @ Copy SPSR (i.e. interrupted task's CPSR) to R0
        
        MOV     R1, SP                         @ Save   FIQ stack pointer
        
        ADD     SP, SP, #12                    @ Adjust FIQ stack pointer 
        
        SUB     R2, LR, #4                     @ Adjust PC for return address to task

        MSR     CPSR_c, #Mode_SYS|I_Bit|F_Bit  @ Change to SYS mode

                                               @ SAVE TASK'S CONTEXT ONTO TASK'S STACK
        STMFD   SP!, {R2}                      @    Push task's PC 
        STMFD   SP!, {R3-R12, LR}              @    Push task's LR and R12-R3
        LDMFD   R1,  {R2-R4}                   @    Restore task's R2-R0 from IRQ stack into R4-R2
        STMFD   SP!, {R0, R2-R4}               @    Push task's R2-R0 (in R4-R2) and SPSR (in R0)
        
                                              @ HANDLE NESTING COUNTER
        LDR     R0,OS_IntNesting_Addr         @ OSIntNesting++;
        LDRB    R1,[R0]
        ADD     R1,R1,#1
        STRB    R1,[R0]

        CMP     R1,#1                         @ if (OSIntNesting == 1) {
        BNE     OS_CPU_FIQ_ISR_1

        LDR     R4,OS_TCBCur_Addr             @     OSTCBCur->OSTCBStkPtr = SP
        LDR     R5,[R4]
        STR     SP,[R5]                       @ }

OS_CPU_FIQ_ISR_1:
        MSR     CPSR_c,#Mode_FIQ|I_Bit|F_Bit  @ Change to FIQ mode (to use the FIQ stack to handle interrupt)
        
        BL      OS_CPU_FIQ_ISR_Handler        @ OS_CPU_FIQ_ISR_Handler();
        
        MSR     CPSR_c,#Mode_SYS|I_Bit|F_Bit  @ Change to SYS mode
        
        BL      OSIntExit                     @ OSIntExit();
        
                                              @ RESTORE TASK'S CONTEXT and RETURN TO TASK
        LDMFD   SP!,{R4}                      @ pop new task's CPSR
        MSR     CPSR_cxsf,r4
        LDMFD   SP!,{R0-R12,LR,PC}            @ pop new task's R0-R12,LR & PC
	.endfunc
	
@*********************************************************************************************************
@                                     POINTERS TO VARIABLES
@*********************************************************************************************************
    
OS_IntNesting_Addr:  .word OSIntNesting
OS_PrioCur_Addr:     .word OSPrioCur
OS_PrioHighRdy_Addr: .word OSPrioHighRdy
OS_Running_Addr:     .word OSRunning
OS_TCBCur_Addr:      .word OSTCBCur
OS_TCBHighRdy_Addr:  .word OSTCBHighRdy

/* Vectored interrupt controller vector address register */
VICVectAddr:         .word   0xFFFFF030

       .end
