# Configuration for nRF52 (ARM)
set(THIRD_PARTY "${CMAKE_CURRENT_SOURCE_DIR}/lib/third_party/nrf5_sdk/modules")

# Placeholder paths
set(SDK_SOURCES
    "${THIRD_PARTY}/nrfx/drivers/src/nrfx_gpiote.c"
)

set(SDK_INCLUDES
    "${THIRD_PARTY}/nrfx/drivers/include"
    "${CMAKE_CURRENT_SOURCE_DIR}/lib/third_party/nrf5_sdk/integration/nrfx"
)

set(MCU_DEFINITIONS
    NRF52840_XXAA
)

# Cortex M4 flags
set(CPU_FLAGS -mthumb -mcpu=cortex-m4 -mfloat-abi=hard -mfpu=fpv4-sp-d16)

add_compile_options(${CPU_FLAGS})
add_link_options(${CPU_FLAGS})