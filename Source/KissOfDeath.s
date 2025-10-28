/*
 * Mein_zweites_ARM_Projekt.S
 *
 *  Created on: 28.09.2021
 *      Author: lach0001
 */

.text		// Ab hier kommen Befehle
.code 32	// Es handelt sich um 32Bit-ARM-Befehle

.global _start	// _startup-Label im gesamten Projekt (global) bekannt.)

_start:		// Labels bekommen immer einen Doppelpunkt.

myStartup:	// Labels (= Sprungmarke) mit nahezu beliebigen Namen

	ldr r13, =0x40001000

	bl delay

	nop					// No Operation: Befehl tut nichts

stop:					// Label als Fangseil
	b	stop			// Ruecksprung auf Fangseil

delay:
	stmfd r13!, {r7, lr}
	ldr r7, =100000
wait:
	subs r7, r7, #1
	bne	wait

	bl delay

	ldmfd r13!, {r7, pc}

.data	// Ab hier kommen Daten

.end	// Programmende


