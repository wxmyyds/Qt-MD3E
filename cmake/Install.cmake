include(CMakePackageConfigHelpers)

set(MD3E_QML_INSTALL_DIR "${CMAKE_INSTALL_LIBDIR}/qt6/qml" CACHE STRING
    "Install destination for Qt-MD3E QML modules")
set(MD3E_HEADER_DIR "${CMAKE_INSTALL_INCLUDEDIR}/Qt-MD3E/md3e")
set(MD3E_LICENSE_DIR "${CMAKE_INSTALL_DATADIR}/licenses/Qt-MD3E")
set(MD3E_CONFIG_DIR "${CMAKE_INSTALL_LIBDIR}/cmake/Qt-MD3E")

function(md3e_install_qml_target target)
    qt_query_qml_module(${target}
        PLUGIN_TARGET plugin TARGET_PATH module_path QMLDIR qmldir TYPEINFO typeinfo
    )
    set(destination "${MD3E_QML_INSTALL_DIR}/${module_path}")
    if(UNIX)
        if(APPLE)
            set(loader_path "@loader_path")
        else()
            set(loader_path "$ORIGIN")
        endif()
        get_filename_component(plugin_dir "${destination}" ABSOLUTE BASE_DIR "${CMAKE_INSTALL_PREFIX}")
        file(RELATIVE_PATH lib_path "${plugin_dir}" "${CMAKE_INSTALL_FULL_LIBDIR}")
        set_property(TARGET ${target} APPEND PROPERTY INSTALL_RPATH "${loader_path}")
        set_property(TARGET ${plugin} PROPERTY INSTALL_RPATH "${loader_path}/${lib_path}")
    endif()
    install(TARGETS ${target} EXPORT Qt-MD3E-Targets
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
        LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"
        ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
    )
    install(TARGETS ${plugin}
        LIBRARY DESTINATION "${destination}"
        RUNTIME DESTINATION "${destination}"
    )
    install(FILES "${typeinfo}" "${qmldir}" DESTINATION "${destination}")
endfunction()

foreach(target IN ITEMS md3e_color md3e_theme md3e_animation md3e_icons md3e_components)
    if(TARGET ${target})
        md3e_install_qml_target(${target})
    endif()
endforeach()

install(FILES LICENSE DESTINATION "${MD3E_LICENSE_DIR}")
if(TARGET md3e_color)
    install(FILES src/color/ColorEngine.h src/color/ColorPalette.h src/color/ColorUtils.h DESTINATION "${MD3E_HEADER_DIR}")
endif()
if(TARGET md3e_theme)
    install(FILES src/theme/ThemeController.h src/theme/InteractionTokens.h src/theme/Appearance.h
        src/theme/Typography.h src/theme/Fonts.h DESTINATION "${MD3E_HEADER_DIR}")
endif()
if(TARGET md3e_animation)
    install(FILES src/animation/Motion.h DESTINATION "${MD3E_HEADER_DIR}")
endif()
if(TARGET md3e_icons)
    install(FILES src/icons/MaterialSymbol.h DESTINATION "${MD3E_HEADER_DIR}")
endif()
if(TARGET md3e_components)
    # Component headers include the flat theme headers (e.g. Appearance.h) by name.
    target_include_directories(md3e_components INTERFACE "$<INSTALL_INTERFACE:${MD3E_HEADER_DIR}>")
    get_target_property(component_headers md3e_components MD3E_HEADERS)
    foreach(header IN LISTS component_headers)
        get_filename_component(component "${header}" DIRECTORY)
        install(FILES "src/components/${header}" DESTINATION "${MD3E_HEADER_DIR}/${component}")
    endforeach()
endif()
if(TARGET md3e_mcu)
    install(TARGETS md3e_mcu cirrus_mcu EXPORT Qt-MD3E-Targets
        ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
    )
    install(FILES src/mcu/McuColorEngine.h src/mcu/McuFactory.h DESTINATION "${MD3E_HEADER_DIR}")
    install(FILES licenses/MaterialColorUtilities-Apache-2.0.txt DESTINATION "${MD3E_LICENSE_DIR}")
endif()

install(EXPORT Qt-MD3E-Targets
    FILE Qt-MD3ETargets.cmake NAMESPACE Qt-MD3E:: DESTINATION "${MD3E_CONFIG_DIR}"
)
configure_package_config_file(cmake/Qt-MD3EConfig.cmake.in
    "${CMAKE_CURRENT_BINARY_DIR}/Qt-MD3EConfig.cmake"
    INSTALL_DESTINATION "${MD3E_CONFIG_DIR}"
    PATH_VARS MD3E_QML_INSTALL_DIR
)
write_basic_package_version_file(
    "${CMAKE_CURRENT_BINARY_DIR}/Qt-MD3EConfigVersion.cmake"
    VERSION ${PROJECT_VERSION} COMPATIBILITY SameMajorVersion
)
install(FILES
    "${CMAKE_CURRENT_BINARY_DIR}/Qt-MD3EConfig.cmake"
    "${CMAKE_CURRENT_BINARY_DIR}/Qt-MD3EConfigVersion.cmake"
    DESTINATION "${MD3E_CONFIG_DIR}"
)
