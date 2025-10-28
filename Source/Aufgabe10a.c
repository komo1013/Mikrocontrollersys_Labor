#include "LPC21xx.H"

#define  BUTTON_1	0x00000400
#define  LED1		0x00010000

// Extern functions

extern void init_serial (void);            	/* Initialize Serial Interface     */
extern int  putchar (int ch);             	/* Write character to Serial Port  */
extern int  getchar (void);			/* Read character from Serial Port */

// Global variables

unsigned int Button1;
unsigned int taste_gedrueckt;

unsigned char character = 'A';

// Function declarations

void ChangeGPIOPinState(unsigned char led);

void delay(int time);

unsigned char taste_lesen();

unsigned char led_on = 0;

void uart_lesen(void);

void led_blinken(unsigned char taste);

int main(void) {
  IODIR1 = 0x00FF0000;	 			// set all ports to output

  init_serial();                           	/* Initialize Serial Interface   */

  while(1) {
    taste_gedrueckt = taste_lesen();
    led_blinken(taste_gedrueckt);
    uart_lesen();
  }
  return 0;
}

void ChangeGPIOPinState(unsigned char led) {
  unsigned int state;

  if (!led_on) {
    led_on = 1;
    state  = 0x00010000;
  }
  else {
    led_on = 0;
    state  = 0x0;
  }

  IOCLR1 = ~state;  	//clear output pins
  IOSET1 =  state;	//set output pins
}

void delay(int time) {
  for (int i = 0; i < time; i++) {
    ;
  }
}

unsigned char taste_lesen() {
  Button1 = IOPIN0 & BUTTON_1;
  if (Button1) {
    return 1;
  }
  else {
    return 0;
  }
}

void uart_lesen(void) {
  character = getchar();
  putchar(character);
}

void led_blinken(unsigned char taste) {

  ChangeGPIOPinState(led_on);

  if (taste) {
    delay(1000000);
  }
  else {
    delay( 100000);
  }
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
