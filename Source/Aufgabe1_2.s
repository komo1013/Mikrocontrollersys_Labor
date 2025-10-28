/*
 * BeispielAufgabe_1.S
 *
 *  Created on: 02.10.2020
 *      Author: tavin
 *
 *	Aufgabe : Addition
 */
.text           /* Specify that code goes in text segment */
.code 32        /* Select ARM instruction set */
.global _start  /* Specify global symbol */
_start:

ldr r0, =-32
ldr r1, =76
  add r2 , r0 , r1
 
 stop:          //endlos schleife
nop
  b stop

.end
