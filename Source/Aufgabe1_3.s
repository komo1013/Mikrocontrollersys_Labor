/*
 * BeispielAufgabe_1.S
 *
 *  Created on: 02.10.2020
 *      Author: tavin
 *
 *	Aufgabe : Addition with unconditonal jump
 */
.text           /* Specify that code goes in text segment */
.code 32        /* Select ARM instruction set */
.global _start  /* Specify global symbol */
_start:
       mov r0, #25      //einfache Addition 
       mov r1, #204
   
     Schleife: 
  add r0 , r1       // addition mit 2 Register 
  b  Schleife        // b ist wie go to befehl und dann der name 


.end
