.text                       /* Specify that code goes in text segment */
.code 32                    /* Select ARM instruction set */

.global _start              /* Specify global symbol */
_start:

  ldr sp, =0x40001000  //stack pointer auf einer Bestimmten Adresse setzen +1 Kbyte
  
  ldr r0, =number1        //Ich nehme die adresse vom erste 4 bytes
  Add r1,r0,#4     // nehme die nächste daten
  
  BL ADD_low
  
stop:       //endloss schleife damit das teil nie wirklich zu ende ge  nop
    b stop


//!!!!!!!!!!!!!Gucke dir Aufgabe 2.3 an!!!!!!!!!!!!
ADD_low:
  stmfd sp!, {r1,lr}
  
    ldr r5,[r0]             // Wert vom Adresse auf Register
    ldr r6,[r1]             // Wert vom Adresse auf Register
    
    Adds r5,r6
    Add lr,#1
   bcs Carry
  mov r9, #0
    
    Add r2,r1,#4
    str r2,[r5]
  Bl ADD_high
  

ldmfd sp!, {r1,pc}


ADD_high:
  stmfd sp!, {r1,lr}
  
  ldr r0,=number2
  
  Add r1,r0, #4

    ldr r5,[r0]
    ldr r6,[r1]
  
  Adds r5,r9
  Add lr,#1
   bcs Carry
  mov r9, #0

  adds r5,r6
  Bcc Carry
   mov r9, #0
   Add r2,r1,#4
  str r2,[r5]

  ldmfd sp!, {r1,pc}

Carry:
   stmfd sp!, {lr}
    mov r9, #1               // carry register
   ldmfd sp!, {pc}

.data				/* Select data field */
.global datstart
number1:
.word 0x1                     //A low
.word 0x5                     //b Low

number2:
.word 0x17                    //A high
.word 0x13                    //B low

number3:



.end
// 99+34+58