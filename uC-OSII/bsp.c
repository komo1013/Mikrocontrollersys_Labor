/*
 * Simple uCOS-II application.
 *
 * Timer initialization sets up TIMER0 to generate the OS clock
 * tick and to generate an IRQ interrupt on slot 0 of the VIC.
 */
#include "includes.h"

/* ----------------------------------------------------------------
 * BSP functions
 * ----------------------------------------------------------------
 */

typedef void(*irq_handler_t)(void);

/* These need to be implemented in the board-support package */
void OS_CPU_IRQ_ISR_Handler(void)
{
	/* Process IRQ interrupts */
	irq_handler_t handler;
	while (VICIRQStatus) {
		/* Get the address of the highest priority handler */
		handler = (irq_handler_t)VICVectAddr;

		/* Execute the handler */
		(*handler)();

		/* Acknowledge the VIC */
		VICVectAddr = 0;
	}
}

void OS_CPU_FIQ_ISR_Handler(void)
{
	return;
}

/* ----------------------------------------------------------------
 * OS Timer Tick
 * ----------------------------------------------------------------
 */
void timer_isr(void)
{
    T0IR = 1;
    OSTimeTick();
}

void timer_init(void)
{
	/* Program a match register to generate a 500ms match.
	* VPB clk is 15MHz, so (p177 User Manual has registers)
	*
	* MR0 = 15MHz * 500ms - 1 = 7499999
	*/
	T0MR0 = 15000000/OS_TICKS_PER_SEC-1;

	/* Interrupt and reset on match register 0 (MR0) */
	T0MCR = 3;

	/* VIC setup */
	/* Write the timer handler address to the VIC
 	 *  - TIMER0 is interrupt source 4, p68 User Manual
	 *  - use priority slot 0
	 */
    VICVectAddr0 = (unsigned int)timer_isr;
    VICVectCntl0 = 0x20 | 4;

	/* Setup the VIC to enable TIMER0 to generate IRQ */
	VICIntSelect &= ~(1 << 4);	/* Clear bit to select IRQ */
	VICIntEnable  =  (1 << 4);	/* Set bit to to enable */

	/* Timer0 enable */
	T0TCR = 1;
}

/* ----------------------------------------------------------------
 * LED control
 * ----------------------------------------------------------------
 */
void led_init()
{
	/* The LEDs are connected to P1.[16..23].
	* Define those pins outputs.
	*/
	IODIR1 = 0x00FF0000;

	/* Turn the LEDs off */
	IOCLR1 = 0x00FF0000;
}

void led_on(int num)
{
	IOSET1 = 1 << (num + 16);
}

void led_off(int num)
{
	IOCLR1 = 1 << (num + 16);
}

/* Button control*/

unsigned char check_button(void) {
	unsigned char button = 0;

// Insert your board support code here

	return button;
}

/* ADC control*/

void init_ADC(void) {

// Insert your board support code here

    return;
}

int getADCvalue(void) {
	int value = 0;

// Insert your board support code here

	return value;
}

