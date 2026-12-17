qt_add_library(md3e_theme SHARED)

set_source_files_properties(Appearance.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(Typography.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(Fonts.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(md3e_theme
    URI MD3E.Theme
    VERSION 1.0
    SOURCES
        ThemeController.h
        ThemeController.cpp
    QML_FILES
        Appearance.qml
        Fonts.qml
        Typography.qml
        Theme.qml
)

target_include_directories(md3e_theme PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
    $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/Qt-MD3E>
)

set(MD3E_THEME_FONT_FILE
    "${CMAKE_CURRENT_SOURCE_DIR}/../../assets/fonts/GoogleSansFlex-VariableFont_GRAD,ROND,opsz,slnt,wdth,wght.ttf")
if(EXISTS "${MD3E_THEME_FONT_FILE}")
    qt_add_resources(md3e_theme "md3e_theme_fonts"
        PREFIX "/MD3E/Theme"
        BASE "${CMAKE_CURRENT_SOURCE_DIR}/../../assets/fonts"
        FILES "${MD3E_THEME_FONT_FILE}"
    )
endif()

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
