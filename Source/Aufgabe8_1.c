#include "LPC21xx.H"

void NonVectoredIRQ (void) __attribute__ ((interrupt ("IRQ")));

void ChangeGPIOPinState(unsigned int state);

void config(void);

int main(void) {
    VICDefVectAddr = (unsigned)NonVectoredIRQ;
    PINSEL0 |= 0x00008000; // setze Bits für PIN14.0 auf 1 (EINT1)
    EXTMODE |=  (1 << 1) ;
    EXTPOLAR &= (1 <<1) ;
    VICIntEnable    = (1 << 15);   // EINT1 aktivieren (VIC Channel 15)

  while(1){
  
  
  
  
  }
//     return 0;
}

void config(void) {

    return;
}

void ChangeGPIOPinState(unsigned int state) {

}

void NonVectoredIRQ (void) {

}


/*  Stubs for various interrupts (may be replaced later)  */
/*  ----------------------------------------------------  */

/*
void IRQ_Routine (void) {
	while (1) ;
}
*/

void FIQ_Routine (void)  {
	while (1) ;
}

void SWI_Routine (void)  {
	while (1) ;
}

void UNDEF_Routine (void) {
	while (1) ;
}