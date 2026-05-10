# Configuration for CH32V30x (RISC-V)
set(THIRD_PARTY "${CMAKE_CURRENT_SOURCE_DIR}/lib/third_party/ch32v30x/Drivers")

# Placeholder paths - to be adjusted per SDK structure
set(SDK_SOURCES
    "${THIRD_PARTY}/CH32V30x_Peripheral_Driver/Src/ch32v30x_gpio.c"
    "${THIRD_PARTY}/CH32V30x_Peripheral_Driver/Src/ch32v30x_rcc.c"
)

set(SDK_INCLUDES
    "${THIRD_PARTY}/CH32V30x_Peripheral_Driver/Inc"
    "${CMAKE_CURRENT_SOURCE_DIR}/lib/third_party/ch32v30x/Core"
)

set(MCU_DEFINITIONS
    CH32V30X
)

# RISC-V specific flags
set(CPU_FLAGS -march=rv32imafc -mabi=ilp32f -msmall-data-limit=8)

add_compile_options(${CPU_FLAGS})
add_link_options(${CPU_FLAGS})