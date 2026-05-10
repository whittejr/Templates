/**
 * @file    bsp.h
 * @brief   Generic Board Support Package interface.
 * @version 0.1.0
 */

#ifndef BSP_H
#define BSP_H

#include <stdint.h>

/**
 * @brief Initialize the hardware (Clock, GPIO, etc.)
 */
void BSP_Init(void);

/**
 * @brief Delay for a specified number of milliseconds.
 */
void BSP_Delay(uint32_t ms);

/**
 * @brief Toggle a debug LED.
 */
void BSP_LED_Toggle(void);

#endif // BSP_H
