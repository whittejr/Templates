# Configuration for STM32F1 family
set(THIRD_PARTY "${CMAKE_CURRENT_SOURCE_DIR}/lib/third_party/stm32cubef1/Drivers")

set(CMSIS_DIR "${CMAKE_CURRENT_SOURCE_DIR}/lib/third_party/stm32cubef1/Drivers/CMSIS/Device/ST/STM32F1xx/Source/Templates/")
set(LINKER_SCRIPT "${CMSIS_DIR}/gcc/linker/STM32F103XB_FLASH.ld")
set(STARTUP_FILE "${CMSIS_DIR}/gcc/startup_stm32f103xb.s")

set(SDK_SOURCES
    ${STARTUP_FILE}
    "${THIRD_PARTY}/STM32F1xx_HAL_Driver/Src/stm32f1xx_hal.c"
    "${THIRD_PARTY}/STM32F1xx_HAL_Driver/Src/stm32f1xx_hal_cortex.c"
    "${THIRD_PARTY}/STM32F1xx_HAL_Driver/Src/stm32f1xx_hal_rcc.c"
    "${THIRD_PARTY}/STM32F1xx_HAL_Driver/Src/stm32f1xx_hal_rcc_ex.c"
    "${THIRD_PARTY}/STM32F1xx_HAL_Driver/Src/stm32f1xx_hal_gpio.c"
    "${THIRD_PARTY}/STM32F1xx_HAL_Driver/Src/stm32f1xx_hal_dma.c"
    "${THIRD_PARTY}/STM32F1xx_HAL_Driver/Src/stm32f1xx_hal_pwr.c"
    "${CMSIS_DIR}/system_stm32f1xx.c"
)

set(SDK_INCLUDES
    "${THIRD_PARTY}/STM32F1xx_HAL_Driver/Inc"
    "${THIRD_PARTY}/CMSIS/Device/ST/STM32F1xx/Include"
    "${THIRD_PARTY}/CMSIS/Core/Include"
)

set(MCU_DEFINITIONS
    USE_HAL_DRIVER
    ${TARGET_MCU}
)

# Cortex M3 flags
set(CPU_FLAGS -mthumb -mcpu=cortex-m3 -mfloat-abi=soft)

add_compile_options(${CPU_FLAGS})
add_link_options(${CPU_FLAGS})