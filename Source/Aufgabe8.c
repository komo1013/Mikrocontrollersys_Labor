#include "LPC21xx.H"

__attribute__ ((interrupt ("FIQ"))) void FIQ_Routine (void);

void initFiq (void);

int main (void) {
	initFiq();				//Initialize the Fast interrupt source
	IOCLR1 = 0x00FF0000;                    //clear the LED pins

	while(1){
		;				//Loop here forever
	}
	return 0;
}

void initFiq(void) {
	IODIR1       = 0x00FF0000;                  // Set the LED pins as outputs
	EXTMODE      = 2;                           // Edge sensitive mode on EINT1
	EXTPOLAR     = 2;                           // raising edge sensitive
	PINSEL0      = 2 << 28;                     // Enable EINT1 on GPIO_0.14
	VICVectAddr0 = (unsigned long) FIQ_Routine; // set interrupt vector in VIC 0
	VICVectCntl0 = 0x20 | 15;                   // use VIC 0 for EINT1 Interrupt
	VICIntEnable = 1 << 15;                     // Enable EINT1 Interrupt
}

/*  Stubs for various interrupts (may be replaced later)  */
/*  ----------------------------------------------------  */

void IRQ_Handler (void) {
	while (1) ;
}

void FIQ_Routine (void)  {
	IOSET1 		= 0x00FF0000;		// Set the LED pins
	EXTINT  	= 0x00000002;		// Clear the peripheral interrupt flag
	VICVectAddr 	= 0x00000001;           // Acknowledge Interrupt
}

void SWI_Routine (void)  {
	while (1) ;
}

void UNDEF_Routine (void) {
	while (1) ;
}
