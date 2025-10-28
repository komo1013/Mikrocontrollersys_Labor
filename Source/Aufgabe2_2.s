.text                   /* Specify that code goes in text segment */
.code 32                /* Select ARM instruction set */

.global _start          /* Specify global symbol */
_start:

mov r0, #0xffffffff            // operand A
mov r1, #2          // operand B
mov r3, #0            // Low speicher
mov r2, #0            // High speicher

multiplikation_unten:        //Anfang meiner Schleife bei dem ich so 
                              //oft lande bis die multiplikation durchgeführt

 CMP r1, #0                  //vergleiche r1 mit 0
 BEQ fertig                  // wenn vergleich = (wahr) go to

    Adds r3, r0            
    bcc carry             // if (überlauf) 
   add r2, #1             // dann ...
    carry:                //else
 sub r1,#1                
b multiplikation_unten    // go to

fertig:

stop:             //endlos schleife
    nop
   b stop

.end
