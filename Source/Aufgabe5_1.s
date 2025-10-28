.text                       /* Specify that code goes in text segment */
.code 32                    /* Select ARM instruction set */

.equ IOPIN0, 0xE0028000
.equ IOSET, 0xE0028004
.equ IODIR, 0xE0028008
.equ IOCLR, 0xE002800C

.equ IOPIN1, 0xE0028010
.equ IOSET1, 0xE0028014
.equ IODIR1, 0xE0028018
.equ IOCLR1, 0xE002801C

.equ IOPIN2, 0xE0028020
.equ IOSET2, 0xE0028024
.equ IODIR2, 0xE0028028
.equ IOCLR2, 0xE002802C

.equ IOPIN3, 0xE0028030
.equ IOSET3, 0xE0028034
.equ IODIR3, 0xE0028038
.equ IOCLR3, 0xE002803C

.global _start            /* Specify global symbol */
_start:

  ldr sp, =0x40001000       // stack pointer auf einer Bestimmten Adresse setzen +1 Kbyte  
  ldr r0, =0x0000000        // alles aus schalten
  ldr r1, =0xFF0000         // alles an

  ldr r4, =IODIR1           // Zum konfiurieren von Eingabe od. Ausgabe
  ldr r5, =IOSET1           // Zum anschalten von LEDS
  ldr r6, =IOCLR1           // Zum ausschalten von LEDs

  str r1, [r4]              // erstmal alle LEDs als ausgabe definieren
  str r1, [r5]               // LEDs anschalten 
                            
    BL delay                // meine verzögerungs schleife siehe unten
                            
  str r1, [r6]              // alles aus

    BL delay                // meine verzögerungs schleife

// reihen blink

 ldr r2, =0x10000           // magisches Blink
 ldr r3, =8                 // wie viele Leds         
reihen_blink:
  str   r2, [r5]
  lsl   r2, #1
  BL    delay                // meine verzögerungs schleife
  subs  r3, #1  
  bne   reihen_blink

dont_stop_me_now:
  nop
  b dont_stop_me_now

delay:                      //delay schleife
  stmfd sp!, {lr}
  ldr r9, =0x1000000  
  start_delay:
    nop
    subs r9,#1
    bne start_delay

  ldmfd sp!, {pc}


.end
