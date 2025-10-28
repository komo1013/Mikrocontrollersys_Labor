#include "LPC21xx.H"

void ChangeGPIOPinState(unsigned int state);
int delay(int delay_time) {
  T0TCR = 0x02;      // Reset timer
  T0PR  = 18432;     // bring Clock down to 1000Mhz
  T0TC  = 0;         // reset timer
  T0TCR = 0x01;      // start timer
  while (T0TC < delay_time) ;
  T0TCR = 0x00;    // stop
  return 0;
}

int main() {
  IODIR1 = 0x00FF0000;    // LEDs als Ausgabe definieren
  IODIR0 = 0x0;
  while (1){
  if (!(IOPIN0 & 0x800)){
  int mask = 0x1FE00;
  for (int zu = 0; zu < 16; zu++) {
    IOPIN1 = mask;
    delay(250);    // warte 1s
    mask = mask << 1;
  }
  }
  else if (!(IOPIN0 & 0x1000)) { 
   int mask = 0x1FE00;
  for (int zu = 0; zu < 16; zu++) {
    IOPIN1 = mask;
    delay(125);    // warte 1s
    mask = mask << 1;
  }}
/*
  else if(IOPIN0 & 0x400){
   int mask =0x10000;
   mask= mask << 1;
   IOPIN1 =mask;
  } 
   else if(IOPIN0 & 0x2000){
   int mask =0x10000;
   mask= mask << 1;
   IOPIN1 =mask;
  }  
  */
}
  return 0;
}

void ChangeGPIOPinState(unsigned int state) {

    return;
}

void IRQ_Routine (void) {
    while (1) ;
}

void FIQ_Routine (void)  {
    while (1) ;
}

void SWI_Routine (void)  {
    while (1) ;
}

void UNDEF_Routine (void) {
    while (1) ;
}
//98+12+65