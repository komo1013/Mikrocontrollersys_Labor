/*
 * Simple uCOS-II application.
 *
 * NOTE: BSP uses FIQ for timer interrupt.
 */

#include "includes.h"
#include "serial.h"

/* ----------------------------------------------------------------
 * uCOS-II
 * ----------------------------------------------------------------
 */

OS_STK TaskMainStack[40];
void TaskMain(void *i);

OS_STK TaskGTimeStack[40];
void TaskGTime(void *i);

OS_STK GetStringTaskStack[40];
void GetStringTask(void *pdata);

OS_STK TestTask1Stack[40];
void TestTask1(void *pdata);

OS_STK TestTask2Stack[40];
void TestTask2(void *pdata);

OS_STK CheckButtonTaskStack[40];
void CheckButtonTask(void *pdata);

OS_STK CheckADCTaskStackHex[40];
void CheckADCTaskHex(void *pdata);

OS_STK CheckADCTaskStackInt[40];
void CheckADCTaskInt(void *pdata);

void SystemInit(void);

int main (void) {

    unsigned int i, j;

    init_ADC();
    led_init();
    led_on(0);
    
    for (j = 0; j < 8; j++) {
	led_on(j);
	for (i = 0; i < 0x200000; i++) ;
	led_off(j);
    }

    OSInit();
    SystemInit();

    OSTaskCreate(TestTask1, (void *)0, &TestTask1Stack[29], 0);
    OSTaskCreate(TestTask2, (void *)0, &TestTask2Stack[29], 1);
    OSTaskCreate(TaskGTime, (void *)0, &TaskGTimeStack[29], 2);
    OSTaskCreate(GetStringTask,  (void *)0, &GetStringTaskStack[29],  3);
    OSTaskCreate(TaskMain,  (void *)0, &TaskMainStack[29],  4);
    OSTaskCreate(CheckButtonTask,  (void *)0, &CheckButtonTaskStack[29],  5);
    OSTaskCreate(CheckADCTaskHex,  (void *)0, &CheckADCTaskStackHex[29],  6);
    OSTaskCreate(CheckADCTaskInt,  (void *)0, &CheckADCTaskStackInt[29],  7);
    OSStart();
    return 0;
}

/* Put the buffer outside the task (into the bss) to move it
 * off the stack
 */
static unsigned int max = 80;
static char   GetStringTask_buffer[80];

void SystemInit(void) {
    timer_init();
    serial_init();
    serial_config(9600, 8, 1, SERIAL_PARITY_NONE);

    return;
}

void TaskGTime(void *i) {

	int tvalue,x;
	char tnumber, narray[15];

	while(1) {

		serial_puts("TaskGTime is running.\r\n");
		serial_puts("OSTime is: ");

 	   	tvalue = OSTimeGet();
	   	x = 0;

	   	for(;;) {
	   		tnumber = tvalue % 10;
	   		narray[x]=0x30 + tnumber;
	   		tvalue = tvalue/10;
	   		if (tvalue == 0) {
	   			break;
	   		}
	   		x++;
	   	}
	   	for(;;) {
	   		serial_putchar(narray[x]);
	   		if (x<=0) {
	   			break;
	   		}
	   		x--;
	    }
	   	serial_puts("\r\n");
 		OSTimeDly(50);
//	 	OSTimeDlyHMSM(0, 0, 0, 500);
	}
}

void TaskMain(void *i) {
 	while(1) {
		serial_puts("TaskMain is running.\r\n");
 		OSTimeDly(50);
//		OSTimeDlyHMSM(0, 0, 0, 500);
	}
}

void GetStringTask(void *pdata) {
	char *str = GetStringTask_buffer;

	while (1) {
		// Read a string (stripping \r\n)
		serial_gets(str, max);

		// Echo the string
		serial_puts("\r\nYou wrote: ");
		if (strlen(str) == 0) {
			serial_puts("nothing");
			serial_puts("\r\n");
		} else {
			serial_puts(str);
			serial_puts("\r\n");
		}
		serial_puts("\r\n");
	}
}

/* LED[0:3] Task: blink ascending */
void TestTask1(void *pdata) {
	int led = 0;

 	while(1) {
	 	led_on(led);
	 	OSTimeDlyHMSM(0, 0, 1, 0);
		led_off(led);
		led++;
		led &= 3;
	}
}

/* LED[4:7] Task: blink descending */
void TestTask2(void *pdata) {
	int led = 3;
 	while(1) {
	 	led_on(led+4);
	 	OSTimeDlyHMSM(0, 0, 0, 250);
		led_off(led+4);
		led--;
		led &= 3;
	}
}

void CheckButtonTask(void *pdata) {
	unsigned char button = 1;

	while(1) {
		button = check_button();

 		if(button) {
			serial_puts("\r\n");
			serial_puts("Button ");
	 		serial_putchar(button + 0x30);
			serial_puts(" pressed\r\n");
 		}
 		OSTimeDly(50);
	}
}

void CheckADCTaskHex(void *pdata) {
	int ADC_value;
	int digit;
	int text[16] = {0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39,	// 0..9
					0x41, 0x42, 0x43, 0x44, 0x45, 0x46};						// A..F

	while(1) {

// Insert your code here

 		OSTimeDly(50);
	}
}

void CheckADCTaskInt(void *pdata) {
	int ADC_value;
	int digit;
	int dont_suppress_zero = 0;	// Flag to indicate if leading zeroes to be suppressed

	int text[10] = {0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39};	// 0..9

	while(1) {

// Insert your code here

 		OSTimeDly(50);
	}
}
