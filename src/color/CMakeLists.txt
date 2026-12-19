qt_add_library(md3e_color SHARED)

set_source_files_properties(ColorUtils.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(md3e_color
    URI MD3E.Color
    VERSION 1.0
    SOURCES
        ColorEngine.h
        ColorEngine.cpp
        ColorPalette.h
        ColorPalette.cpp
        ColorRoles_p.h
    QML_FILES
        ColorUtils.qml
)

target_include_directories(md3e_color PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
    $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/Qt-MD3E>
)

target_link_libraries(md3e_color PUBLIC
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
)
