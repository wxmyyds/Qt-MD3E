cmake_minimum_required(VERSION 3.21)
project(QtMD3EGallery LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Qml Quick)

# Local preview tool built from tools/gallery. It is opt-in
# (-DMD3E_BUILD_GALLERY=ON), depends on the real MD3E modules, and nothing in
# the library depends on it.
if(NOT TARGET md3e_theme OR NOT TARGET md3e_components)
    message(FATAL_ERROR "Qt-MD3E-Gallery requires the parent Qt-MD3E build with Theme and Components")
endif()

qt_add_executable(Qt-MD3E-Gallery
    main.cpp
)

qt_add_qml_module(Qt-MD3E-Gallery
    URI QtMD3E.Gallery
    VERSION 1.0
    QML_FILES
        Main.qml
        Gallery.qml
        ComponentPage.qml
        PropertyPanel.qml
        ThemeControls.qml
)

target_link_libraries(Qt-MD3E-Gallery PRIVATE
    Qt6::Quick
    md3e_color
    md3e_theme
)

if(TARGET md3e_components)
    target_link_libraries(Qt-MD3E-Gallery PRIVATE md3e_components)
endif()
if(TARGET md3e_animation)
    target_link_libraries(Qt-MD3E-Gallery PRIVATE md3e_animation)
endif()
if(TARGET md3e_icons)
    target_link_libraries(Qt-MD3E-Gallery PRIVATE md3e_icons)
endif()
