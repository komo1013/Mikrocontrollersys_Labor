/**
 * \file serial.h
 * \brief Serial port API
 *
 * The functions debug_init() and debug() implement non-RTOS
 * serial port initialization and a blocked debug output. The
 * debug() function can be used in 'error message and die'
 * situations.
 */
#ifndef SERIAL_H
#define SERIAL_H

/* Serial port debug interface */
void debug_init();

void debug(char *msg);

/* Serial port RTOS interface */
int serial_init();

/* Read a character from the serial port */
int serial_getchar();

/* Write a character to the serial port */
int serial_putchar(char ch);

/* Write a string to the serial port */
int serial_puts(char *msg);

/* Read a string */
int serial_gets(char *msg, unsigned max);

/* Serial port configuration.
 *
 * UART1 configuration: Ch 9 pp101-114 User Manual.
 *
 * The LPC213x devices use the VPB clock to generate
 * a 16x baud-rate clock reference to the UART.
 *
 * Examples:
 * VPB clock = 15MHz.
 *
 * Baud rate   Divisor
 * ---------   -------
 *    9600		 97
 *   14400		 65
 *   19200		 48
 *   38400		 24
 *   57600		 16
 *  115200		  8
 *
 * and the VPB clock could be 60MHz on the LPC devices,
 * it just happens to reset to CPU clock divided by 4.
 */
#define SERIAL_CLOCK (15000000/16)
#define SERIAL_PARITY_NONE       0
#define SERIAL_PARITY_ODD        1
#define SERIAL_PARITY_EVEN       2
#define SERIAL_PARITY_FORCE_ONE  3
#define SERIAL_PARITY_FORCE_ZERO 4

int serial_config(
	unsigned int baud_rate,
	unsigned int data_width,
	unsigned int stop_bits,
	unsigned int parity);

#endif
