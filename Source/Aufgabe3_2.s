.text                     /* Specify that code goes in text segment */
.code 32                  /* Select ARM instruction set */

.global _start            /* Specify global symbol */
_start:

 mov r1, #5            // count

 mov r0 , #0            // sum

 ldr r5, =datstart        //zeiger auf der ersten zahl

coole_Schleife:

 ldr r6, [r5], #4         // rufe denn wert vom zeiger r5 in r6 und erhöhe denn zeiger auf 4
 add r0, r6
// delay Sub routine
// LR PC+1 aus der Vorlesung (macht das was der BL-befehl auch macht ist nur aufwendig)
mov R3, #4                //zusätzlicher parameter zur Bestimmung wi lange mein delay sein soll
 BL first_rout
 NOP

 subs r1, #1             // countdown
 BNE coole_Schleife      // rücksetzer falls ergebnis nicht null ist

stop:             //endlos schleife
    nop
   b stop

first_rout:
 stmfd sp!,{r3,r7,lr} // extra Absicherung vom meiner Adresse wo ich war und meiner werte im Stack

 mov r7 ,r3       // cool down wert

BNN:    // die Schleife ist einfach nur um zeit zu schinden
 sub r7, #1       // zählt vom Wert des registers runter
 cmp r7, #0        // wenn der wert null ist wird ein flag gesetzt
 BNE BNN // sorgt dafür das sich die schleife solange wiederholt bis das flag gesetzt ist 


 ldmfd sp!, {r3,r7,pc} // auslesen von denn werten die ich vor dem unter programm hatte und meiner adresse zu dem wo ich hin will

.data                     /* Select data field */
.global datstart
datstart:
/*.word 0x010003
.word 0x000f3
.word 0x000f07
.word 0x0006
.word 0x00781
*/
.word 0x0001
.word 0x0002
.word 0x0003


.end
.text                       /* Specify that code goes in text segment */
.code 32                    /* Select ARM instruction set */

.global _start            /* Specify global symbol */
_start:


.data				/* Select data field */
.global datstart
datstart:

.end
