.text                       /* Specify that code goes in text segment */
.code 32                    /* Select ARM instruction set */

.equ IOPIN0, 0xE0028000
.equ IOSET0, 0xE0028004
.equ IODIR0, 0xE0028008
.equ IOCLR0, 0xE002800C

.equ IOPIN1, 0xE0028010
.equ IOSET1, 0xE0028014
.equ IODIR1, 0xE0028018
.equ IOCLR1, 0xE002801C

.global _start            /* Specify global symbol */
_start:
  ldr sp, =0x40001000       // stack pointer auf einer Bestimmten Adresse setzen +1 Kbyte  
  ldr r0, =0x0000000        // alles aus schalten
  ldr r1, =0xFF0000         // alles an

  ldr r4, =IODIR1           // Zum konfiurieren von Eingabe od. Ausgabe
  ldr r5, =IOSET1           // Zum anschalten von LEDS
  ldr r6, =IOCLR1           // Zum ausschalten von LEDs
dont_stop_me_now:
   str r1, [r4]              // erstmal alle LEDs als ausgabe definieren
  str r1, [r5]               // LEDs anschalten 
                            
   BL delay                // meine verzögerungs schleife siehe unten
  str r1, [r6]              // alles aus
    BL delay                // meine verzögerungs schleife
// reihen blink
 ldr r7, =0x8000            //
 ldr r2, =0x10000           // magisches Blink
 ldr r3, =8                 // wie viele Leds         
reihen_blink:
  str   r2, [r5]            //LED Anmachen
  str   r7, [r6]            //LED Ausmachen
  lsl   r2, #1
  lsl   r7, #1
  BL    delay                // meine verzögerungs schleife
  subs  r3, #1  
  bne   reihen_blink
  str   r7, [r6]

  nop
  b dont_stop_me_now

delay:                      //delay schleife
  stmfd sp!, {lr}
 ldr r9, =0x100000
  start_delay:
    subs r9,#1
    bne start_delay

  ldmfd sp!, {pc}


.end
