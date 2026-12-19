add_library(md3e_mcu STATIC)

target_sources(md3e_mcu PRIVATE
    McuColorEngine.h
    McuColorEngine.cpp
)

# The bundled upstream C++ library plus the 2021/2025 dynamic-color spec port.
add_subdirectory("${CMAKE_CURRENT_SOURCE_DIR}/../../third-party/material-color-utilities"
                 "${CMAKE_CURRENT_BINARY_DIR}/mcu-core")

target_include_directories(md3e_mcu PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
    $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/Qt-MD3E>
)

target_link_libraries(md3e_mcu
    PUBLIC
        md3e_color
        Qt6::Core
        Qt6::Gui
    PRIVATE
        cirrus_mcu
)
set_target_properties(md3e_mcu PROPERTIES POSITION_INDEPENDENT_CODE ON)
