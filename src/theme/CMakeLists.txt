qt_add_library(md3e_theme SHARED)

qt_add_qml_module(md3e_theme
    URI MD3E.Theme
    VERSION 1.0
    DEPENDENCIES MD3E.Color
    SOURCES
        InteractionTokens.h
        ThemeController.h
        ThemeController.cpp
        Appearance.h
        Appearance.cpp
        Fonts.h
        Fonts.cpp
        Typography.h
        Typography.cpp
)

target_include_directories(md3e_theme PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
    $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/Qt-MD3E>
)

target_link_libraries(md3e_theme PUBLIC
    md3e_color
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
)

if(MD3E_WITH_MCU)
    target_link_libraries(md3e_theme PRIVATE md3e_mcu)
    target_compile_definitions(md3e_theme PRIVATE MD3E_HAS_MCU)
endif()
