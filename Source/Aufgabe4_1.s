.text               /* Specify that code goes in text segment */
.code 32            /* Select ARM instruction set */

.global _start      /* Specify global symbol */
_start:
 ldr r0, =5
 ldr r2, =11
 BL sub_1


stop:       //endloss schleife damit das teil nie wirklich zu ende geht
  nop
    b stop

sub_1:       // 1 subroutin mit subraktion 
  stmfd sp!, {r2, lr}     // werte in den Stack schieben
 
  ldr r2, =17
  subs r0, r2
  Bl macht_was
  
  ldmfd sp!, {r2, pc}     // Sachen Aus dem Stack rausholen

macht_was:
  stmfd sp!, {lr}
  sub r0,r0
  bl macht_nix

  ldmfd sp!, {pc}
macht_nix:
stmfd sp!, {lr}
ldmfd sp!, {pc}
.end