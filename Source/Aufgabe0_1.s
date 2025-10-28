/*
 * Aufgabe_1_1.S
 *
 *  Created on: 02.10.2020
 *      Author: tavin
 *
 *	Aufgabe : Addition
 */
.text /* Specify that code goes in text segment */
.code 32 /* Select ARM instruction set */
.global _start /* Specify global symbol */
_start:

mystart:
	mov	r2, #0		/* this is just a dummy value to check register r0 */
	mov	r3, #25		/* load first value */
	mov	r7, #204	/* load second value */
	add	r2, r3, r7	/* form the sum of the two values */
	nop

stop:
	bal stop
.end
