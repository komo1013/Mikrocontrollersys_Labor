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
  ldr r2, =IOPIN0           // checke taster
  ldr r7, =IODIR0
  ldr r4, =IODIR1           // Zum konfiurieren von Eingabe od. Ausgabe
  ldr r5, =IOSET1           // Zum anschalten von LEDS
  ldr r6, =IOCLR1           // Zum ausschalten von LEDs
  str r1, [r4]              // erstmal alle LEDs als ausgabe definieren
  str r0, [r7]              // alle Taster als ausgänge definieren
main:

  ldr r7, =0x10000          // erste LED soll Blinken
  ldr r1, =0x400            // die position vom taster
bl taster_eins                          //check taster eins
  ldr r7, =0x40000          // erste LED soll Blinken
  ldr r1, =0x800            // die position vom taster
bl taster_eins                          //check taster e
  ldr r7, =0x100000          // erste LED soll Blinken
  ldr r1, =0x1000            // die position vom taster
bl taster_eins                          //check taster eins
  ldr r7, =0x400000          // erste LED soll Blinken
  ldr r1, =0x2000            // die position vom taster
bl taster_eins                          //check taster eins


  b main

taster_eins:
  push {lr}
  ldr r0, [r2]
  ANDs r1, r0             // denn Wert vom taster überprüfen
  Beq taster_eins_an
  str r7, [r5]
  lsl r7, #1
  str r7, [r6]
 // lsr r7, #1
b taster_eins_aus

taster_eins_an:  
//  ANDs r1, r0             // denn Wert vom taster überprüfen
//  Bne taster_eins_aus
  str r7, [r6]            
  lsl r7, #1                
  str r7, [r5]
taster_eins_aus:
  
  pop {pc}

.end
//94+11+99