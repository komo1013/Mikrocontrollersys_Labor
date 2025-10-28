/* ucos_ex1_start.s */
 /*... added by wu... */
     .equ    PLL_SETUP,      1
     .equ    MAM_SETUP,      1
     .equ	RAM_INTVEC,		 1
/*---add end by wu---*/

    .global main
    .global _start

    /* Symbols defined by the linker script */
    .global _etext
    .global _data
    .global _edata
    .global _bss
    .global _ebss

    /* External functions */
    .global OS_CPU_IRQ_ISR
    .global OS_CPU_FIQ_ISR

    .text
    .arm

/* ----------------------------------------------------------------
 * Exception vectors
 * ----------------------------------------------------------------
 */
_start:

    b reset  /* reset */
    b loop   /* undefined instruction */
    b loop   /* software interrupt */
    b loop   /* prefetch abort */
    b loop   /* data abort */
    nop      /* reserved for the bootloader checksum */
    ldr pc, irq_addr
    ldr pc, fiq_addr

irq_addr: .word OS_CPU_IRQ_ISR
fiq_addr: .word OS_CPU_FIQ_ISR

/* ----------------------------------------------------------------
 * LPC21xx PLL setup
 * ----------------------------------------------------------------
 */

reset:

.if PLL_SETUP
    /* Use r0 for indirect addressing */
    ldr	r0, PLLBASE
    mov	r1, #PLLFEED1
    mov	r2, #PLLFEED2

# Configure and Enable PLL
    /* PLLCFG = PLLCFG_VALUE */
    mov	r3, #PLLCFG_VALUE
    str r3, [r0, #PLLCFG_OFFSET]

    /* PLLCON = PLLCON_PLLE */
    mov	r3, #PLLCON_PLLE
    str r3, [r0, #PLLCON_OFFSET]

    /* PLLFEED = PLLFEED1, PLLFEED2 */

    str r1, [r0, #PLLFEED_OFFSET]
    str r2, [r0, #PLLFEED_OFFSET]

    /* 	while ((PLLSTAT & PLLSTAT_PLOCK) == 0); */
# Wait until PLL Locked
pll_loop:
    ldr r3, [r0, #PLLSTAT_OFFSET]
    ANDS    R3, R3, #PLLSTAT_PLOCK
#    tst	r3, #PLLSTAT_PLOCK
    beq	pll_loop

# Switch to PLL Clock
    /* PLLCON = PLLCON_PLLC|PLLCON_PLLE */
    mov	r3, #PLLCON_PLLC|PLLCON_PLLE
    str r3, [r0, #PLLCON_OFFSET]

    /* PLLFEED = PLLFEED1, PLLFEED2 */
    str r1, [r0, #PLLFEED_OFFSET]
    str r2, [r0, #PLLFEED_OFFSET]
.endif
/* ----------------------------------------------------------------
 * LPC21xx MAM setup
 * ----------------------------------------------------------------
 */
#mam_init:
.if MAM_SETUP
    /* Use r0 for indirect addressing */
    ldr	r0, =MAMBASE

    /* MAMCR = MAMCR_VALUE */
    mov	r1, #MAMCR_VALUE
    str r1, [r0, #MAMCR_OFFSET]

    /* MAMTIM = MAMTIM_VALUE */
    mov	r1, #MAMTIM_VALUE
    str r1, [r0, #MAMTIM_OFFSET]
.endif

/*... add start by wu... */

# Memory Mapping (when Interrupt Vectors are in RAM)
        .equ    MEMMAP, 0xE01FC040  /* Memory Mapping Control */
.ifdef RAM_INTVEC
                LDR     R0, =MEMMAP
                MOV     R1, #2
                STR     R1, [R0]
.endif

/* ----------------------------------------------------------------
 * LPC21xx stacks setup

 * ----------------------------------------------------------------
 */
stacks_init:
    ldr r0, STACK_START

    /* FIQ mode stack */
    msr CPSR_c, #FIQ_MODE|IRQ_DISABLE|FIQ_DISABLE
    mov sp, r0
    sub r0, r0, #FIQ_STACK_SIZE

    /* IRQ mode stack */
    msr CPSR_c, #IRQ_MODE|IRQ_DISABLE|FIQ_DISABLE
    mov sp, r0
    sub r0, r0, #IRQ_STACK_SIZE

    /* Supervisor mode stack */
    msr CPSR_c, #SVC_MODE|IRQ_DISABLE|FIQ_DISABLE
    mov sp, r0
    sub r0, r0, #SVC_STACK_SIZE

    /* Undefined mode stack */
    msr CPSR_c, #UND_MODE|IRQ_DISABLE|FIQ_DISABLE
    mov sp, r0
    sub r0, r0, #UND_STACK_SIZE

    /* Abort mode stack */
    msr CPSR_c, #ABT_MODE|IRQ_DISABLE|FIQ_DISABLE
    mov sp, r0
    sub r0, r0, #ABT_STACK_SIZE

    /* System mode stack */
/*    msr CPSR_c, #SYS_MODE|IRQ_DISABLE|FIQ_DISABLE*/
    msr CPSR_c, #SYS_MODE
    mov sp, r0

    /* Leave the processor in system mode */

#  Setup a default Stack Limit (when compiled with "-mapcs-stack-check")
                SUB     SL, SP, #SYS_STACK_SIZE

/*... start add by wu...*/
# Relocate .data section (Copy from ROM to RAM)
                LDR     R1, data_source
                LDR     R2, data_start
                LDR     R3, data_end
LoopRel:        CMP     R2, R3
                LDRLO   R0, [R1], #4
                STRLO   R0, [R2], #4
                BLO     LoopRel

# Clear .bss section (Zero init)
                MOV     R0, #0
                LDR     R1, bss_start
                LDR     R2, bss_end
LoopZI:         CMP     R1, R2
                STRLO   R0, [R1], #4
                BLO     LoopZI

/*...add end by wu...*/

 /* Jump to main */
    bl  main

/* Catch return from main */
loop:   b   loop

/* ----------------------------------------------------------------
 * 8-bit constants
 * ----------------------------------------------------------------
 *
 * These 8-bit constants are used as immediate values and offsets.
 */

/* PLL configuration */
    .equ PLLCON_OFFSET,   0x0
    .equ PLLCFG_OFFSET,   0x4
    .equ PLLSTAT_OFFSET,  0x8
    .equ PLLFEED_OFFSET,  0xC

    .equ PLLCON_PLLE,    (1 << 0)
    .equ PLLCON_PLLC,    (1 << 1)
    .equ PLLSTAT_PLOCK,  (1 << 10)
    .equ PLLFEED1,        0xAA
    .equ PLLFEED2,        0x55

    .equ PLLCFG_VALUE,    0x23	/* Used for 15MHz clock */


/* MAM configuration */
    .equ MAMCR_OFFSET,   0x0
    .equ MAMTIM_OFFSET,  0x4

    .equ MAMCR_VALUE,    0x2  /* fully enabled */
    .equ MAMTIM_VALUE,   0x4  /* fetch cycles  */

/* Stack configuration */
    /* Processor modes  */
    .equ USE_MODE,       0x10 /*added by wu*/
    .equ FIQ_MODE,       0x11
    .equ IRQ_MODE,       0x12
    .equ SVC_MODE,       0x13  /* reset mode */
    .equ ABT_MODE,       0x17
    .equ UND_MODE,       0x1B
    .equ SYS_MODE,       0x1F

    /* Stack sizes */
    .equ FIQ_STACK_SIZE, 0x00000004    /*  0x00000080, 32x32-bit words */
    .equ IRQ_STACK_SIZE, 0x00000080
    .equ SVC_STACK_SIZE, 0x00000004    /*  0x00000080 */
    .equ ABT_STACK_SIZE, 0x00000004    /*  0x00000010 4x32-bit words */
    .equ UND_STACK_SIZE, 0x00000000    /* *0x00000010*/
    .equ SYS_STACK_SIZE, 0x00000400    /* 256x32-bit words */

    /* CPSR interrupt disable bits */
    .equ IRQ_DISABLE,    0x80  /* when I bit is set, IRQ is disabled */
    .equ FIQ_DISABLE,    0x40  /* when F bit is set, FIQ is disabled */

/* ----------------------------------------------------------------
 * 32-bit constants (and storage)
 * ----------------------------------------------------------------
 *
 * These 32-bit constants are used in ldr statements.
 */

/* LPC SRAM starts at 0x40000000, and there is 16Kb = 4000h */
STACK_START:	.word   0x40004000
PLLBASE:        .word   0xE01FC080
MAMBASE:        .word   0xE01FC000

/* Linker symbols */
data_source:    .word   _etext
data_start:     .word   _data
data_end:       .word   _edata
bss_start:      .word   _bss
bss_end:        .word   _ebss

        .end
