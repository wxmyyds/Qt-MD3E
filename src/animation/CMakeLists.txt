qt_add_library(md3e_animation SHARED)

qt_add_qml_module(md3e_animation
    URI MD3E.Animation
    VERSION 1.0
    DEPENDENCIES MD3E.Theme
    SOURCES Motion.h
)

target_include_directories(md3e_animation PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>
    $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/Qt-MD3E>
)

target_link_libraries(md3e_animation PUBLIC md3e_theme Qt6::Qml)
