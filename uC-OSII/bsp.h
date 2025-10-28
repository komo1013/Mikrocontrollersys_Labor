/*
 * Simple uCOS-II application.
 */

 /* OS timer */
void timer_init(void);


/* LED control */
void led_init();

void led_on(int num);

void led_off(int num);


/* Button control*/
unsigned char check_button(void);


/* ADC control*/

void init_ADC(void);

int getADCvalue(void);
