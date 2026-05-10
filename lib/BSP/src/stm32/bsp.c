#include "bsp.h"

#ifdef USE_HAL_DRIVER
#include "main.h" // In STM32, main.h usually includes the HAL

void BSP_Init(void) {
    HAL_Init();
    // SystemClock_Config() etc.
}

void BSP_Delay(uint32_t ms) {
    HAL_Delay(ms);
}

void BSP_LED_Toggle(void) {
    // HAL_GPIO_TogglePin(...)
}
#endif
