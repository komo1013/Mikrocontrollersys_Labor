#include "LPC21XX.H"

#define CR     0x0D


int main() {


    return 0;
}


/*  Stubs for various interrupts (may be replaced later)  */
/*  ----------------------------------------------------  */

void IRQ_Handler (void) {
	while (1) ;
}

void FIQ_Routine (void)  {
        while (1);
}

void SWI_Routine (void)  {
	while (1) ;
}

void UNDEF_Routine (void) {
	while (1) ;
}
