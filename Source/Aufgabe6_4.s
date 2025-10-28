.text                       /* Specify that code goes in text segment */
.code 32                    /* Select ARM instruction set */

.equ U0THR, 0xE000C000
.equ U0LCR, 0xE000C00C
.equ U0DLL, 0xE000C000
.equ U0DLM, 0xE000C004
.equ U0LSR, 0xE000C014

.global _start
_start:
dont_stop_me_now:

  ldr sp, =0x40001000       // stack pointer auf einer Bestimmten Adresse setzen +1 Kbyte
  bl start_sending
  bl send_two
  b dont_stop_me_now

start_sending:
  //push {lr}
  ldr r0, =mesg
  //lese routine
zaehler_schleife:
submsg:
  ldr r2, = (1 << 5)          // 5 Bit in einem Register setzen
  ldr r1, = [U0LSR]           // inhalt vom U0LCR in einem Register
  tst r2, r1                  // prüft das 5 Bit von U0LCR da da das THCE Bit ist
    bne submsg                // wenn nicht versuche es noch einmal
  ldr r3,= U0THR              //die stelle wo ich sachen rüber schicke um mit cont zu komunizieren
  ldr r4, [r0] ,#1            // char für char die buchstaben von mseg holen und dann immer um einen Byte verschieben
  str r4,[r3]                 // der Char der in r4 gespeichert ist an die serrielle schnittstelle schicken
  cmp r4, #0                  // überprüfe ob ich ne 0 hab um schleife zu beenden
      bne zaehler_schleife

//  pop {pc}
  mov pc, lr
send_two:
  mov pc,lr

.global _main
_main:
.data				/* Select data field */
mesg:
.asciz "\nmomo_"
.asciz "ist_cool\n"
.asciz "und_kann_microcontroller_programieren\0"
.end



//89+76+67