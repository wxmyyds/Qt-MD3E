find_package(Qt6 REQUIRED COMPONENTS Test)

if(TARGET md3e_color)
    qt_add_executable(color_palette_tests test_color_palette.cpp)
    target_link_libraries(color_palette_tests PRIVATE md3e_color Qt6::Test)
    target_compile_definitions(color_palette_tests PRIVATE
        MD3E_DATA_DIR="${PROJECT_SOURCE_DIR}/src/color/data"
    )
    add_test(NAME color_palette_tests COMMAND color_palette_tests)
endif()

if(TARGET md3e_mcu)
    qt_add_executable(mcu_color_tests test_mcu_color.cpp)
    target_link_libraries(mcu_color_tests PRIVATE md3e_mcu Qt6::Test)
    target_compile_definitions(mcu_color_tests PRIVATE
        MD3E_MCU_REFERENCE="${CMAKE_CURRENT_SOURCE_DIR}/data/mcu_reference.json"
        MD3E_DATA_DIR="${CMAKE_CURRENT_SOURCE_DIR}/data"
    )
    add_test(NAME mcu_color_tests COMMAND mcu_color_tests)
endif()

if(TARGET md3e_theme)
    qt_add_executable(theme_color_tests test_theme_color.cpp)
    target_link_libraries(theme_color_tests PRIVATE md3e_theme Qt6::Test)
    if(TARGET md3e_mcu)
        target_compile_definitions(theme_color_tests PRIVATE MD3E_HAS_MCU)
    endif()
    add_test(NAME theme_color_tests COMMAND theme_color_tests)
endif()

if(TARGET md3e_components)
    qt_add_executable(state_layer_tests test_state_layer.cpp)
    target_link_libraries(state_layer_tests PRIVATE md3e_components Qt6::Test)
    add_test(NAME state_layer_tests COMMAND state_layer_tests)
endif()

get_property(native_tests DIRECTORY PROPERTY TESTS)
if(native_tests)
    set_tests_properties(${native_tests} PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_IM_MODULE=compose;QT_IM_MODULES=compose")
endif()

add_subdirectory(qml)
