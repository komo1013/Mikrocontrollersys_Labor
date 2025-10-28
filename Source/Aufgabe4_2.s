.text                       /* Specify that code goes in text segment */
.code 32                    /* Select ARM instruction set */

.global _start            /* Specify global symbol */
_start:
  ldr sp, =0x40001000  //stack pointer auf einer Bestimmten Adresse setzen +1 Kbyte
  
  ldr r4, =8           // Count
  ldr r5, =0x0f        // Maske
  ldr r6, =0           // BCd_cy
  ldr r7,  =0          // Result
  
  ldr r0,=0x2    // numA  im Bcd gecodet
  ldr r1,=0x499    // numB  im Bcd gecodet

The_final_countdown:
  
  Cmp r4,#0      
  beq The_end
  Bl mask  
    
           
  Add r7,r2          //Resultat abspeichern
  ror r0, #4             // rotation der summeA um 4 Bit 
  ror r1, #4             // rotation der summeB um 4 Bit 
  ror r7, #4
 sub r4, #1
 b The_final_countdown

The_end:

stop:       //endloss schleife damit das teil nie wirklich zu ende ge  nop
    b stop

mask:         // maskierung meiner BCD zahlen
  stmfd sp!, {r4,r5,r7,lr}
  
    and r2,r0,r5        //r2= tem1
    and r3,r1,r5        //r3= tem2
    add r2,r3       // alles aufsummieren
    add r2,r6           //das carry nicht vergessen
    subs r2, #10
    bmi negativ
    ldr r6, =1
mask_end:


  ldmfd sp!, {r4,r5,r7,pc} // WRONGGG

negativ:
  ldr r6, =0
  Add r2,#10
  b mask_end
.end
