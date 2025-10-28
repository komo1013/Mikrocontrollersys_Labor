.text                       /* Specify that code goes in text segment */
.code 32                    /* Select ARM instruction set */
.equ U0THR, 0xE000C000
.equ U0LCR, 0xE000C00C
.equ U0DLL, 0xE000C000
.equ U0DLM, 0xE000C004
.equ U0LSR, 0xE000C014
.global _start              /* Specify global symbol */
_start:
  ldrh r0, =U0LCR
  ldrh r1, =0x83
  strh r1, [r0]
  ldrh r2, =0x78             //0x78 = 120 =((18,432*(10²)³)/(16*9600))
  ldrh r3, =U0DLL
  strh r2, [r3]
  ldrh r1, =0x3              // das DLAB-Bit ist position 7. 
  strh r1, [r0]
.data                       /* Select data field */
mesg:


.end5 
