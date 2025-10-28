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
 subs r1, #1             // countdown
 BNE coole_Schleife      // rücksetzer falls ergebnis nicht null ist

stop:             //endlos schleife
    nop
   b stop

.data                     /* Select data field */
.global datstart
datstart:
.word 0x0001
.word 0x0002
.word 0x0003


.end  //29+26+23 
