.text                       /* Specify that code goes in text segment */
.code 32                    /* Select ARM instruction set */

.global _start              /* Specify global symbol */
_start:

mov r0, #0x00001                          // A ERste zähl High
mov r1, #0x0001                           // B ERste zähl low
mov r2, #0x002c                           // C zweite zähl High
mov r3, #0x0ff                          // D zweite zähl Low
 // Prozess Teil 1
adds r7, r1, r3                // Addition der unteren teile der Werte
  bcc  alles_locker                 // im fall eines überlaufes laufe weiter 
                                    //wenn nicht überspringe zur zeile mit alles_locker
    mov r4,#1                     // increment überlauf ist passiert
  
   alles_locker:

// Prozess Teil 2

adds r6, r0, r2                // der oberen Teile der Werte 
  bcs  alles_cool                 // im fall eines überlaufes laufe weiter wenn 
                                  //nicht überspringe zur zeile mit alles_cool 
    mov r5, r6                    // carry überlauf der Großen teile der Werte

   alles_cool:
 
// Prozess Teil 3
  adds r6, r4                  // der erste überlauf wird dazu addiert zum großen teil
    bcs alles_geschmeidig        // im fall eines überlaufes laufe weiter wenn 
                                  //nicht überspringe zur zeile mit alles_geschmeidig
      add r5,r6

   alles_geschmeidig:

loop_endless:

  nop

    b loop_endless

.end
