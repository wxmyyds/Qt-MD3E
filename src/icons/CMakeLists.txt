qt_add_library(md3e_icons SHARED)

qt_add_qml_module(md3e_icons
    URI MD3E.Icons
    VERSION 1.0
    SOURCES MaterialSymbol.h MaterialSymbol.cpp
)

target_include_directories(md3e_icons PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
    $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/Qt-MD3E>
)

target_link_libraries(md3e_icons PUBLIC Qt6::Qml Qt6::Quick)
