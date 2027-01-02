# The launcher loads compiled MD3E plugins and reads only Gallery pages from disk.
qt_add_executable(Qt-MD3E-Gallery main.cpp)
target_link_libraries(Qt-MD3E-Gallery PRIVATE Qt6::Quick)
if(MD3E_WITH_MCU)
    target_link_libraries(Qt-MD3E-Gallery PRIVATE md3e_mcu)
    target_compile_definitions(Qt-MD3E-Gallery PRIVATE MD3E_HAS_MCU)
endif()
set(gallery_modules md3e_color md3e_theme md3e_icons md3e_components)
if(TARGET md3e_animation)
    list(APPEND gallery_modules md3e_animation)
endif()
set(gallery_paths)
foreach(module IN LISTS gallery_modules)
    qt_query_qml_module(${module} PLUGIN_TARGET plugin TARGET_PATH module_path)
    add_dependencies(Qt-MD3E-Gallery ${plugin})
    list(APPEND gallery_paths "${module_path}")
endforeach()
# Reconfiguration can leave disabled modules in the QML output directory.
file(GENERATE OUTPUT "${CMAKE_BINARY_DIR}/gallery-preview/modules.list"
    CONTENT "$<JOIN:${gallery_paths},\n>\n")

set_target_properties(Qt-MD3E-Gallery PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/libexec")
configure_file(run-build-tree.sh.in "${CMAKE_BINARY_DIR}/bin/Qt-MD3E-Gallery"
    FILE_PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE GROUP_READ GROUP_EXECUTE WORLD_READ WORLD_EXECUTE
    @ONLY)
