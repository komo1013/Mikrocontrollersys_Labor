.text                       /* Specify that code goes in text segment */
.code 32                    /* Select ARM instruction set */

.global _start              /* Specify global symbol */
_start:
// Division 
  
  mov r0, #15 //Dividenden das wo von man abzieht 
  mov r1, #5 // Divisor das was abgezogen wird 
  Bl div      //Sub Programm division in Zeile 22
//mit Bl wird der Wert vom Program Counter Automatisch im LinkRegister/R14 Geschpeichert

stop:       //endloss schleife damit das teil nie wirklich zu ende geht
  nop
    b stop


No_division:    // falls ich hier lande dann wird frau lehning sauer weil ich durch null teilen wollte
  mov r2, #1    // fehler register zeigt das ich was dummes machen wollte
    b divend

div:
 stmfd sp!, {r4, lr}      // werte vor dem sub Programm im Stack schreiben damit sie nicht verloren gehen
    CMP r1, #0                // überprüfe ob division möglich ist
    BEQ No_division           // springe zum teil wo frau lehning sauer wird falls fehler da ist 
 
 mov r4,#0                    // Quotient auf null setzen
 Prozess:

  subs r0, r1                 // Ich gucke wie oft der dividend
  add r4, #1
 BCS Prozess
 sub r4, #1
 Add r0, r1
 mov r1, r4
divend:
ldmfd sp!, {r4, pc}

//48+83+98
.end
