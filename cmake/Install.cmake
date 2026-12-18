# Installation rules for the Qt-MD3E modules, headers and public CMake package.
# Kept in one place so the stage-one layout can grow without touching modules.

include(CMakePackageConfigHelpers)

set(MD3E_QML_INSTALL_DIR "${CMAKE_INSTALL_LIBDIR}/qt6/qml" CACHE PATH
    "Install destination for Qt-MD3E QML modules")
set(MD3E_ARCHIVE_DESTINATION "${CMAKE_INSTALL_LIBDIR}")
set(MD3E_INCLUDE_DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/Qt-MD3E")

function(md3e_install_qml_target target)
    install(TARGETS ${target}
        EXPORT Qt-MD3E-Targets
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
        LIBRARY DESTINATION "${MD3E_QML_INSTALL_DIR}/${ARGV1}"
        ARCHIVE DESTINATION "${MD3E_ARCHIVE_DESTINATION}"
        INCLUDES DESTINATION "${MD3E_INCLUDE_DESTINATION}"
    )
    install(FILES
        "${CMAKE_CURRENT_BINARY_DIR}/${ARGV1}/qmldir"
        OPTIONAL
        DESTINATION "${MD3E_QML_INSTALL_DIR}/${ARGV1}"
    )
endfunction()

install(FILES
    "${CMAKE_CURRENT_SOURCE_DIR}/LICENSE"
    "${CMAKE_CURRENT_SOURCE_DIR}/licenses/MaterialColorUtilities-Apache-2.0.txt"
    DESTINATION "${CMAKE_INSTALL_DATADIR}/licenses/Qt-MD3E"
)

# Export the modules as a CMake package so applications can find_package(Qt-MD3E).
if(MD3E_BUILD_COLOR)
    install(TARGETS md3e_color
        EXPORT Qt-MD3E-Targets
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
        LIBRARY DESTINATION "${MD3E_QML_INSTALL_DIR}/MD3E/Color"
        ARCHIVE DESTINATION "${MD3E_ARCHIVE_DESTINATION}"
        INCLUDES DESTINATION "${MD3E_INCLUDE_DESTINATION}"
    )
endif()
install(FILES
    src/color/ColorEngine.h
    src/color/ColorPalette.h
    DESTINATION "${MD3E_INCLUDE_DESTINATION}/md3e"
    OPTIONAL
)

if(MD3E_BUILD_THEME)
    install(TARGETS md3e_theme
        EXPORT Qt-MD3E-Targets
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
        LIBRARY DESTINATION "${MD3E_QML_INSTALL_DIR}/MD3E/Theme"
        ARCHIVE DESTINATION "${MD3E_ARCHIVE_DESTINATION}"
        INCLUDES DESTINATION "${MD3E_INCLUDE_DESTINATION}"
    )
endif()
if(MD3E_WITH_MCU)
    # md3e_mcu is a static helper linked privately into md3e_theme; install it
    # without exporting the vendored color-engine helper library.
    install(TARGETS md3e_mcu
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
        LIBRARY DESTINATION "${MD3E_QML_INSTALL_DIR}/MD3E/Theme"
        ARCHIVE DESTINATION "${MD3E_ARCHIVE_DESTINATION}"
        INCLUDES DESTINATION "${MD3E_INCLUDE_DESTINATION}"
    )
    install(FILES
        src/mcu/McuColorEngine.h
        src/mcu/McuFactory.h
        DESTINATION "${MD3E_INCLUDE_DESTINATION}/md3e"
    )
endif()
if(MD3E_BUILD_ANIMATION)
    install(TARGETS md3e_animation
        EXPORT Qt-MD3E-Targets
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
        LIBRARY DESTINATION "${MD3E_QML_INSTALL_DIR}/MD3E/Animation"
        ARCHIVE DESTINATION "${MD3E_ARCHIVE_DESTINATION}"
        INCLUDES DESTINATION "${MD3E_INCLUDE_DESTINATION}"
    )
endif()
if(MD3E_BUILD_ICONS)
    install(TARGETS md3e_icons
        EXPORT Qt-MD3E-Targets
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
        LIBRARY DESTINATION "${MD3E_QML_INSTALL_DIR}/MD3E/Icons"
        ARCHIVE DESTINATION "${MD3E_ARCHIVE_DESTINATION}"
        INCLUDES DESTINATION "${MD3E_INCLUDE_DESTINATION}"
    )
endif()
if(MD3E_BUILD_COMPONENTS)
    install(TARGETS md3e_components
        EXPORT Qt-MD3E-Targets
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
        LIBRARY DESTINATION "${MD3E_QML_INSTALL_DIR}/MD3E/Components"
        ARCHIVE DESTINATION "${MD3E_ARCHIVE_DESTINATION}"
        INCLUDES DESTINATION "${MD3E_INCLUDE_DESTINATION}"
    )
endif()

# QML files are compiled into the module resources, and additionally installed
# beside the plugin so qmllint and Qt Creator can resolve the QML types.
foreach(module_path IN ITEMS
        "MD3E/Color"
        "MD3E/Theme"
        "MD3E/Animation"
        "MD3E/Icons"
        "MD3E/Components")
    if(EXISTS "${CMAKE_BINARY_DIR}/${module_path}")
        install(DIRECTORY "${CMAKE_BINARY_DIR}/${module_path}/"
            DESTINATION "${MD3E_QML_INSTALL_DIR}/${module_path}"
            FILES_MATCHING
            PATTERN "*.qml"
            PATTERN "qmldir"
            PATTERN "*.qmltypes"
            PATTERN "*.so*"
            PATTERN "*.dylib"
            PATTERN "*.dll"
        )
    endif()
endforeach()

install(EXPORT Qt-MD3E-Targets
    FILE Qt-MD3ETargets.cmake
    NAMESPACE Qt-MD3E::
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/Qt-MD3E"
)
include(CMakePackageConfigHelpers)
write_basic_package_version_file(
    "${CMAKE_CURRENT_BINARY_DIR}/Qt-MD3EConfigVersion.cmake"
    VERSION ${PROJECT_VERSION}
    COMPATIBILITY SameMajorVersion
)
file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/Qt-MD3EConfig.cmake"
    "include(\"\${CMAKE_CURRENT_LIST_DIR}/Qt-MD3ETargets.cmake\")\n")
install(FILES
    "${CMAKE_CURRENT_BINARY_DIR}/Qt-MD3EConfig.cmake"
    "${CMAKE_CURRENT_BINARY_DIR}/Qt-MD3EConfigVersion.cmake"
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/Qt-MD3E"
)
