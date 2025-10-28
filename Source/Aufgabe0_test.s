/*
 * Aufgabe_1_1.S
 *
 *  Created on: 02.10.2020
 *      Author: tavin
 *
 *	Aufgabe : Test
 */
.text           /* Specify that code goes in text segment */
.code 32        /* Select ARM instruction set */
.global _start  /* Specify global symbol */
_start:

mystart:
	mov	r0,  #0		
	mov	r1,  #1		
	mov	r2,  #2	
	mov	r3,  #3	
	mov	r4,  #4	
	mov	r5,  #5	
	mov	r6,  #6	
	mov	r7,  #7	
	mov	r8,  #8	
	mov	r9,  #9	
	mov	r10, #10	
	mov	r11, #11
	mov	r12, #12	
	        
        nop

stop:
	bal stop
.end
