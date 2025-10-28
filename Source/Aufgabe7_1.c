/*
 * Aufgabe71.S
 *
 *  Created on: 09.12.2020
 *      Author: Flo
 */

#include "LPC21xx.H"

int main(void) {
  int nibble_1_low      =0x000F;
  int nibble_2_low      =0x00F0;
  int nibble_3_high     =0x0F00;
  int nibble_4_high     =0xF000;
  int wert              =0x12345678;
  int drei_punkt_eins   = wert & nibble_1_low;
  drei_punkt_eins       = drei_punkt_eins << 8;  
  int drei_punkt_zwei   = !wert;
  int drei_punkt_drei   = wert | !nibble_2_low;

    return 0;
}

void IRQ_Routine (void) {while (1) ;}
void FIQ_Routine (void) {while (1) ;}
void SWI_Routine (void) {while (1) ;}
void UNDEF_Routine (void) {while (1) ;}