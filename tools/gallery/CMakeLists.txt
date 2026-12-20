# Only the native plugins must be built. Gallery and the component library's
# QML types are discovered by the launcher every time the application starts.
qt_add_executable(Qt-MD3E-Gallery main.cpp)
target_link_libraries(Qt-MD3E-Gallery PRIVATE Qt6::Quick)
if(MD3E_WITH_MCU)
    target_link_libraries(Qt-MD3E-Gallery PRIVATE md3e_mcu)
    target_compile_definitions(Qt-MD3E-Gallery PRIVATE MD3E_HAS_MCU)
endif()
foreach(module IN ITEMS md3e_color md3e_theme)
    qt_query_qml_module(${module} PLUGIN_TARGET plugin)
    add_dependencies(Qt-MD3E-Gallery ${plugin})
endforeach()

set_target_properties(Qt-MD3E-Gallery PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/libexec")
configure_file(run-build-tree.sh.in "${CMAKE_BINARY_DIR}/bin/Qt-MD3E-Gallery"
    FILE_PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE GROUP_READ GROUP_EXECUTE WORLD_READ WORLD_EXECUTE
    @ONLY)
