cmake_minimum_required(VERSION 3.22)
project(${TARGET_MCU} C CXX ASM)

set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

set(EXECUTABLE "firmware")

if(NOT DEFINED MCU_VENDOR)
    set(MCU_VENDOR "stm32")
    message(STATUS "MCU_VENDOR não definida! Usando default: stm32")
endif()

if(NOT DEFINED MCU_FAMILY)
    message(FATAL_ERROR "MCU_FAMILY não definida!")
endif()

# Inclui a configuração específica do fabricante e chip
include("${CMAKE_CURRENT_SOURCE_DIR}/cmake/mcu/${MCU_VENDOR}/${MCU_FAMILY}.cmake")

if("${LINKER_SCRIPT}" STREQUAL "")
    message(FATAL_ERROR "ERRO: A variável LINKER_SCRIPT está vazia! Verifique o seu arquivo ${MCU_FAMILY}.cmake.")
endif()

# Algumas SDKs podem não ter fontes (ex: apenas cabeçalhos para registros)
if("${SDK_SOURCES}" STREQUAL "")
    message(WARNING "AVISO: A variável SDK_SOURCES está vazia.")
endif()

file(GLOB_RECURSE APP_SOURCES CONFIGURE_DEPENDS
    "core/src/*.c"
    "lib/BSP/src/*.c"
    "lib/components/*.c"
)
file(GLOB_RECURSE HEADER_FILES CONFIGURE_DEPENDS 
    "core/inc/*.h" 
    "lib/BSP/inc/*.h" 
    "lib/components/*.h"
)

set(APP_INCLUDES "")
foreach(HEADER ${HEADER_FILES})
    get_filename_component(HEADER_DIR ${HEADER} DIRECTORY)
    list(APPEND APP_INCLUDES ${HEADER_DIR})
endforeach()

if(APP_INCLUDES)
    list(REMOVE_DUPLICATES APP_INCLUDES)
endif()

add_executable(${EXECUTABLE} ${APP_SOURCES} ${SDK_SOURCES})

target_include_directories(${EXECUTABLE} PRIVATE 
    ${APP_INCLUDES}
    ${SDK_INCLUDES} 
)

target_compile_definitions(${EXECUTABLE} PRIVATE ${MCU_DEFINITIONS})

target_compile_options(${EXECUTABLE} PRIVATE 
    -Wall 
    -Wpedantic 
    -Wno-unused-parameter
    -Wno-macro-redefined
)

target_link_options(${EXECUTABLE} PRIVATE
    -T${LINKER_SCRIPT}
    -Wl,-Map=${CMAKE_PROJECT_NAME}.map
    --specs=nosys.specs
    --specs=nano.specs
    -Wl,--print-memory-usage
    -Wl,--gc-sections
)

target_link_libraries(${EXECUTABLE} PRIVATE -lc -lm)

add_custom_command(TARGET ${EXECUTABLE} POST_BUILD
    COMMAND ${CMAKE_SIZE} $<TARGET_FILE:${EXECUTABLE}>
)
set_target_properties(${EXECUTABLE} PROPERTIES SUFFIX ".elf")