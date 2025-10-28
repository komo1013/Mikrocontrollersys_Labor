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

OS_STK TaskMainStack[100];
void TaskMain(void* i);

OS_STK TaskGTimeStack[100];
void TaskGTime(void* i);

int main(void) {

	OSInit();
	timer_init();
	serial_init();
	serial_config(9600, 8, 1, SERIAL_PARITY_NONE);

	OSTaskCreate(TaskMain, (void*)0, &TaskMainStack[99], 0);
	OSTaskCreate(TaskGTime, (void*)0, &TaskGTimeStack[99], 1);

	OSStart();
	return 0;
}

void TaskMain(void* i) {

	int tvalue, x;
	char tnumber, narray[15];

	while (1) {

		serial_puts("TaskGTime is running.\r\n");
		serial_puts("OSTime is: ");

		tvalue = OSTimeGet();
		x = 0;

		for (;;) {
			tnumber = tvalue % 10;
			narray[x] = 0x30 + tnumber;
			tvalue = tvalue / 10;
			if (tvalue == 0) {
				break;
			}
			x++;
		}
		for (;;) {
			serial_putchar(narray[x]);
			if (x <= 0) {
				break;
			}
			x--;
		}
		serial_puts("\r\n");
		OSTimeDly(50);
	}
}

void TaskGTime(void* i) {
	while (1) {
		serial_puts("TaskMain is running.\r\n");
		OSTimeDly(50);
	}
}
