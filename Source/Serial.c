/******************************************************************************/
/*  This file is part of the uVision/ARM development tools                    */
/*  Copyright KEIL ELEKTRONIK GmbH 2002-2004                                  */
/******************************************************************************/
/*                                                                            */
/*  SERIAL.C:  Low Level Serial Routines                                      */
/*                                                                            */
/******************************************************************************/

#include "LPC21xx.H"          /* LPC21xx definitions               */

#define CR     0x0D

void init_serial (void)  {    /* Initialize Serial Interface       */
    PINSEL0 = 0x00000005;     /* Enable RxD0 and TxD0              */
    U0LCR = 0x83;             /* 8 bits, no Parity, 1 Stop bit     */
//  U0DLL = 97;               /* 9600 Baud Rate @ 12MHz VPB Clock  */
    U0DLL = 120;              /* 9600 Baud Rate @ 15MHz VPB Clock  */
    U0LCR = 0x03;             /* DLAB = 0                          */
}

/* implementation of putchar (also used by printf function to output data)    */
int putchar (int ch)  {       /* Write character to Serial Port    */

  if (ch == '\n')  {
      while (!(U0LSR & 0x20));
      U0THR = CR;             /* output CR */
  }
  while (!(U0LSR & 0x20));
  return (U0THR = ch);
}

/* implementation of getchar (also used by printf function to input data)    */
int getchar (void)  {         /* Read character from Serial Port   */

  while (!(U0LSR & 0x01));

  return (U0RBR);
}

