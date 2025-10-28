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

int main(void) {
  IODIR0 = 0x00FF0000;    // LEDs als Ausgabe definieren
  IOPIN1 = 0x00FF0000;    // LEDS an machen
  delay(1000);            // warte 1s
  IOCLR1 = 0x00FF0000;    // Alle LEDS ausmachen
  delay(1000);            // warte 1s
  
  while (1){
  int mask = 0x1FE00;
  for (int zu = 0; zu < 16; zu++) {
    IOPIN1 = mask;
    delay(500);    // warte 1s
    mask = mask << 1;
  }
  int zu = 0;}
  return 0;
}

void ChangeGPIOPinState(unsigned int state) {
  return;
}

void IRQ_Routine(void) {
  while (1)
    ;
}

void FIQ_Routine(void) {
  while (1)
    ;
}

void SWI_Routine(void) {
  while (1)
    ;
}

void UNDEF_Routine(void) {
  while (1)
    ;
}
