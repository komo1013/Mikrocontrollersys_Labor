.text                       /* Specify that code goes in text segment */
.code 32                    /* Select ARM instruction set */

.equ U0THR, 0xE000C000
.equ U0LCR, 0xE000C00C
.equ U0DLL, 0xE000C000
.equ U0DLM, 0xE000C004
.equ U0LSR, 0xE000C014

.global _start            /* Specify global symbol */
_start:
  do_not_stop:
  nop
  bl submsg
  add r6,#1
b do_not_stop

submsg:// ub
  //ldr r0, = 0x20
  push {lr}
  ldr r2, = (1 << 5)
  ldr r1, = [U0LSR]
  tst r2, r1
bne submsg
  ldr r0,= 'T'
  ldr r3,= U0THR
  str r0,[r3]
  pop {pc}

.global _main
  _main:

  .data				/* Select data field */

mesg:


.end
