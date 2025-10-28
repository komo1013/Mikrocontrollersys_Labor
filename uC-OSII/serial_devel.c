
/* ----------------------------------------------------------------
 * developing code ...
 * ----------------------------------------------------------------
 */
#ifdef OLD
#define CR     0x0D
void serial_init(void)  {               /* Initialize Serial Interface       */
  PINSEL0 = 0x00050000;                  /* Enable RxD1 and TxD1              */
  U1LCR = 0x83;                          /* 8 bits, no Parity, 1 Stop bit     */
  U1DLL = 97;                            /* 9600 Baud Rate @ 15MHz VPB Clock  */
  U1LCR = 0x03;                          /* DLAB = 0                          */
}

void serial_isr_init(void)
{
	/* VIC setup */
	/* Write the UART1 handler address to the VIC
 	 *  - UART1 is interrupt source 7, p68 User Manual
	 *  - use priority slot 1
	 */
    VICVectAddr1 = (unsigned long)serial_isr;
    VICVectCntl1 = 0x20 | 7;

	/* Setup the VIC to enable UART1 to generate IRQ */
	VICIntSelect &= ~(1 << 7);	/* Clear bit 7 to select IRQ */
	VICIntEnable  =  (1 << 7);	/* Set bit to to enable */
}

int putchar (int ch)  {                  /* Write character to Serial Port    */

  if (ch == '\n')  {
    while (!(U1LSR & 0x20));
    U1THR = CR;                          /* output CR */
  }
  while (!(U1LSR & 0x20));
  return (U1THR = ch);
}

int getchar (void)  {                    /* Read character from Serial Port   */

  while (!(U1LSR & 0x01));

  return (U1RBR);
}

static char tx_msg[] = "Transmit!\r\n";
static int tx_len = 11;
static int tx_index = 0;

void tx_go(void)
{
	OS_CPU_SR cpu_sr;
	OS_ENTER_CRITICAL();

	/* Enable transmit interrupts */
	U1IER = 0x02; /* THRE interrupt enable */

	/* Write the first character of the message */
    U1THR = tx_msg[tx_index++];

	OS_EXIT_CRITICAL();
}

void rx_go(void)
{
	OS_CPU_SR cpu_sr;
	OS_ENTER_CRITICAL();

	/* Enable receiver interrupts */
	U1IER = 0x01; /* RBR interrupt enable */

	OS_EXIT_CRITICAL();
}
#endif
