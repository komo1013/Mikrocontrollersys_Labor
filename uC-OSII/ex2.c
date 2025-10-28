/*
 * Simple uCOS-II application.
 *
 * A serial port echo task (which also blinks one of four LEDs)
 * and a blinking LED task (which rotates on LED on through
 * four LEDs).
 */
#include "includes.h"
#include "serial.h"

/* ----------------------------------------------------------------
 * uCOS-II
 * ----------------------------------------------------------------
 */
OS_STK TestTask1Stack[100];
void TestTask1(void *pdata);

OS_STK TestTask2Stack[100];
void TestTask2(void *pdata);

int  main (void)
{
    unsigned int i, j;

    led_init();
    led_on(0);
    for (j = 0; j < 8; j++) {
		led_on(j);
		for (i = 0; i < 0x200000; i++) ;
		led_off(j);
	}

    OSInit();
	OSTaskCreate(TestTask1, (void *)0, &TestTask1Stack[99], 0);
    OSStart();
	return 0;
}

/* Put the buffer outside the task (into the bss) to move it
 * off the stack
 */
static unsigned int max = 80;
static char   TestTask1_buffer[80];

/* LED[0:3] Task: blink ascending */
void TestTask1(void *pdata)
{
	int led = 0;
  	int status;
	unsigned int iter;
	char *str = TestTask1_buffer;

	timer_init();
	serial_init();

//	status = serial_config(115200, 8, 1, SERIAL_PARITY_NONE);
	status = serial_config(9600, 8, 1, SERIAL_PARITY_NONE);
	if (status < 0) {
		debug("Error: serial_config!\r\n");
	}

//	debug("\r\nStart!\r\n");

   	status = serial_puts("\r\n\r\n-----------------------------------\r\n");
   	status |= serial_puts("Welcome to uCOS-II!\r\n");
   	status |= serial_puts("-----------------------------------\r\n");
	if (status < 0) {
		debug("Error: serial_puts!\r\n");
	}

   	status = serial_puts("\r\nThis application will echo characters received.\r\n");
   	status |= serial_puts("When a line of text is received on the serial port,\r\n");
   	status |= serial_puts("one of four LEDs (LED[0:3]) is blinked on the MCB2130.\r\n");
   	status |= serial_puts("A second task rotates the other four LEDs (LED[4:7]) every 250ms.\r\n\r\n");
	if (status < 0) {
		debug("Error: serial_puts!\r\n");
	}

	OSTaskCreate(TestTask2, (void *)0, &TestTask2Stack[99], 1);

	iter = 0;
 	while(1) {
		iter++;
	 	led_on(led);

	   	status = serial_puts("uCOS-II> ");
		if (status < 0) {
			debug("Error: serial_puts!\r\n");
		}

		// Read a string (stripping \r\n)
		serial_gets(str, max);

		// Echo the string
		serial_puts("\r\nYou wrote: ");
		if (strlen(str) == 0) {
			serial_puts("nothing");
		} else {
			serial_puts(str);
		}
		serial_puts("\r\n");

		led_off(led);
		led++;
		led &= 3;
	}
}

/* LED[4:7] Task: blink descending (250ms blink time) */
void TestTask2(void *pdata)
{
	int led = 3;
 	while(1) {
	 	led_on(led+4);
	 	OSTimeDlyHMSM(0, 0, 0, 250);
		led_off(led+4);
		led--;
		led &= 3;
	}
}
