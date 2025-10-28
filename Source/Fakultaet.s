.text
.code 32 
.global _start 
_start:

.global main 
main:

    ldr sp, =0x40001000 
    ldr r0, =5          // unsigned int zahl = 5;
    bl fakultaet        // ergebnis = fakultaet(zahl);
    nop 
stop: 
    b stop 

fakultaet:
    stmfd r13!,{r4, lr} // unsigned int fakultaet(int wert) {
    mov r1, #1          // unsigned int ergebnis = 1;
    mov r4, r0          // (save wert)
    subs r0, r0, #1     // wert = wert-1
    blgt fakultaet      // ergebnis = (wert)*fakultaet(wert-1);
    mul r1, r4, r1      // }
    ldmfd r13!,{r4, pc} // return ergebnis;
.data
.end