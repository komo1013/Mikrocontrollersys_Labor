/*
 * Aufgabe_6.S
 *
 *  Created on: 10.03.2023
 *      Author: tavin
 *
 *	Aufgabe : Serielle Schnittstelle
 */
.text           /* Specify that code goes in text segment */
.code 32        /* Select ARM instruction set */
.global _start  /* Specify global symbol */
_start:
  nop
  bl sub
dont_stop_me_now:
  nop
  b dont_stop_me_now
sub:
push {li}
.equ PINSEL0, 0xE002C000
.equ PINSEL1, 0xE002C004
.equ PINSEL2, 0xE002C014
pop {pc}

.data				/* Select data field */
mesg:


.end
