/*
 * Aufgabe_1_1.S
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
  mov r0, #25      //einfache Addition 
  mov r1, #204
add r2 , r0 , r1   //einfache Addition mit 3 register
   
stop:             //endlos schleife
  nop
  b stop

.end
