/*
 * BeispielAufgabe_1.S
 *
 *  Created on: 02.10.2020
 *      Author: tavin
 *
 *	Aufgabe : Addition with conditonal jump
 */
.text           /* Specify that code goes in text segment */
.code 32        /* Select ARM instruction set */
.global _start  /* Specify global symbol */
_start:
   mov r1, #1
Schleife:     
    adds r2, r1       // addition mit 2 Register 
  bcc  Schleife        // bcc ist wie go to befehl dann der name zu den mann hingeht 
                      // maximal Wert 4294967295 Weil FFFFFFF
                      //wenn si3e sich fragen woher ich hab gezählt Takt 4,7 Mega Hz
  stop: 
     nop              // springe in die nächste zeile
      b stop
      
      
.end
 // 55+92+23