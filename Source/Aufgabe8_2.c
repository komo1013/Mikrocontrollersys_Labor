#include "LPC21xx.H"

void NonVectoredIRQ (void) __attribute__ ((interrupt ("IRQ")));

void ChangeGPIOPinState(unsigned int state);


int main(void) {

//     return 0;
}


void ChangeGPIOPinState(unsigned int state) {
    
    return;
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