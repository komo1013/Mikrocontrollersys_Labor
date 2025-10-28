/*
 * Simple uCOS-II application.
 *
 * Main creates a task, and that task creates another.
 * The two tasks each control 4 of the 8 MCB2130 LEDs.
 * The first task blinks its 4 LEDs every 1s in an ascending
 * pattern, while the second task blinks its 4 LEDs four
 * times faster in a descending pattern.
 *
 * NOTE: BSP uses FIQ for timer interrupt.
 */
#include "includes.h"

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

/* LED[0:3] Task: blink ascending */
void TestTask1(void *pdata)
{
	int led = 0;

	timer_init();

	OSTaskCreate(TestTask2, (void *)0, &TestTask2Stack[99], 1);

 	while(1) {
	 	led_on(led);
	 	OSTimeDlyHMSM(0, 0, 1, 0);
		led_off(led);
		led++;
		led &= 3;
	}
}

/* LED[4:7] Task: blink descending */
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
