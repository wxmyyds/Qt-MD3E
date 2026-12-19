cmake_minimum_required(VERSION 3.21)

project(Qt-MD3E
    VERSION 0.1.0
    DESCRIPTION "Modular Material Design 3 Expressive Component Library for Qt"
    LANGUAGES CXX
)

include(GNUInstallDirs)
include(CTest)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE Release CACHE STRING "Build type" FORCE)
endif()

option(MD3E_BUILD_COLOR "Build the MD3E.Color module (semantic roles + theming engine)" ON)
option(MD3E_BUILD_THEME "Build MD3E.Theme (Light/Dark, seed colors, role overrides)" ${MD3E_BUILD_COLOR})
option(MD3E_BUILD_ANIMATION "Build MD3E.Animation (expressive motion tokens)" ${MD3E_BUILD_THEME})
option(MD3E_BUILD_ICONS "Build MD3E.Icons (Material Symbols renderer)" ON)
option(MD3E_BUILD_COMPONENTS "Build MD3E.Components" ${MD3E_BUILD_THEME})
option(MD3E_WITH_MCU "Build the optional native Material Color Utilities engine" ${MD3E_BUILD_COLOR})
option(MD3E_BUILD_GALLERY "Build the local Qt-MD3E-Gallery preview tool (tools/gallery)" OFF)

if(NOT MD3E_BUILD_COLOR AND NOT MD3E_BUILD_ICONS)
    message(FATAL_ERROR "Enable at least one standalone module: MD3E.Color or MD3E.Icons")
endif()
if(NOT MD3E_BUILD_COLOR)
    if(MD3E_BUILD_THEME OR MD3E_BUILD_COMPONENTS OR MD3E_WITH_MCU)
        message(FATAL_ERROR
            "MD3E_BUILD_COLOR is required by Theme, Components and MCU; disable those modules too")
    endif()
endif()
if(MD3E_BUILD_ANIMATION AND NOT MD3E_BUILD_THEME)
    message(FATAL_ERROR "MD3E_BUILD_ANIMATION requires MD3E_BUILD_THEME (motion tokens are owned by MD3E.Theme)")
endif()
if(MD3E_BUILD_COMPONENTS AND NOT MD3E_BUILD_THEME)
    message(FATAL_ERROR "MD3E_BUILD_COMPONENTS requires MD3E_BUILD_THEME")
endif()
if(MD3E_BUILD_COMPONENTS AND NOT MD3E_BUILD_ICONS)
    message(FATAL_ERROR "MD3E_BUILD_COMPONENTS requires MD3E_BUILD_ICONS")
endif()

find_package(Qt6 6.5 REQUIRED COMPONENTS Core Gui Qml Quick)
# Tests only need QtTest when BUILD_TESTING is on.
qt_standard_project_setup(REQUIRES 6.5)
if(QT_KNOWN_POLICY_QTP0004)
    qt_policy(SET QTP0004 NEW)
endif()

set(MD3E_QML_IMPORT_PATH "${CMAKE_BINARY_DIR}/qml" CACHE PATH
    "Directory where the module QML files are staged for local development")
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
set(QT_QML_OUTPUT_DIRECTORY "${MD3E_QML_IMPORT_PATH}")

# Every QML module is its own shared library so importing one module does not
# pull in unrelated optional modules (module-level trimming).
set(BUILD_SHARED_LIBS ON)

if(MD3E_BUILD_COLOR)
    add_subdirectory(src/color)
endif()
if(MD3E_WITH_MCU)
    add_subdirectory(src/mcu)
endif()
if(MD3E_BUILD_THEME)
    add_subdirectory(src/theme)
endif()
if(MD3E_BUILD_ANIMATION)
    add_subdirectory(src/animation)
endif()
if(MD3E_BUILD_ICONS)
    add_subdirectory(src/icons)
endif()
if(MD3E_BUILD_COMPONENTS)
    add_subdirectory(src/components)
endif()
if(MD3E_BUILD_GALLERY)
    if(NOT MD3E_BUILD_THEME OR NOT MD3E_BUILD_COMPONENTS)
        message(FATAL_ERROR "MD3E_BUILD_GALLERY requires MD3E_BUILD_THEME and MD3E_BUILD_COMPONENTS")
    endif()
    add_subdirectory(tools/gallery)
endif()

if(BUILD_TESTING)
    add_subdirectory(tests)
endif()

include(cmake/Install.cmake)
