find_package(Qt6 REQUIRED COMPONENTS Test)

# Native MCU parity with the official material-color-utilities reference.
if(MD3E_WITH_MCU)
    qt_add_executable(mcu_color_tests
        test_mcu_color.cpp
    )
    target_include_directories(mcu_color_tests PRIVATE
        ${CMAKE_SOURCE_DIR}/src/color
        ${CMAKE_SOURCE_DIR}/src/mcu
    )
    target_link_libraries(mcu_color_tests PRIVATE
        md3e_mcu
        md3e_color
        Qt6::Core
        Qt6::Gui
        Qt6::Test
    )
    target_compile_definitions(mcu_color_tests PRIVATE
        MD3E_MCU_REFERENCE="${CMAKE_SOURCE_DIR}/tests/data/mcu_reference.json"
        MD3E_DATA_DIR="${CMAKE_SOURCE_DIR}/tests/data"
    )
    add_test(NAME mcu_color_tests COMMAND mcu_color_tests)
endif()

# Compiled-in default palette (spec 2021, seed #669cb1) for both modes.
qt_add_executable(color_palette_tests
    test_color_palette.cpp
)
target_include_directories(color_palette_tests PRIVATE
    ${CMAKE_SOURCE_DIR}/src/color
)
target_link_libraries(color_palette_tests PRIVATE
    md3e_color
    Qt6::Core
    Qt6::Gui
    Qt6::Test
)
target_compile_definitions(color_palette_tests PRIVATE
    MD3E_DATA_DIR="${CMAKE_SOURCE_DIR}/src/color/data"
)
add_test(NAME color_palette_tests COMMAND color_palette_tests)

# Theme colour results in both configurations: the MCU engine must generate the
# reference palette from a seed, the static engine must keep the default exact.
if(MD3E_BUILD_THEME)
    qt_add_executable(theme_color_tests
        test_theme_color.cpp
    )
    target_include_directories(theme_color_tests PRIVATE
        ${CMAKE_SOURCE_DIR}/src/theme
        ${CMAKE_SOURCE_DIR}/src/color
    )
    target_link_libraries(theme_color_tests PRIVATE
        md3e_theme
        md3e_color
        Qt6::Core
        Qt6::Gui
        Qt6::Test
    )
    if(MD3E_WITH_MCU)
        target_compile_definitions(theme_color_tests PRIVATE MD3E_HAS_MCU)
    endif()
    add_test(NAME theme_color_tests COMMAND theme_color_tests)
endif()

# QML-level tests: live singleton roles, overrides, theme switching. A tiny
# host executable imports the QML modules so qmltestrunner sees their
# resources; the import path points at the staged build tree as well.
if(MD3E_BUILD_THEME)
    qt_add_executable(qml_test_runner runner.cpp)
    target_link_libraries(qml_test_runner PRIVATE md3e_color md3e_theme Qt6::Qml Qt6::Quick)
    if(TARGET md3e_mcu)
        target_link_libraries(qml_test_runner PRIVATE md3e_mcu)
    endif()
    if(TARGET md3e_icons)
        target_link_libraries(qml_test_runner PRIVATE md3e_icons)
    endif()
    if(TARGET md3e_components)
        target_link_libraries(qml_test_runner PRIVATE md3e_components)
    endif()
    add_test(
        NAME qml_color_tests
        COMMAND Qt6::qmltestrunner -input ${CMAKE_SOURCE_DIR}/tests/qml
    )
    set_tests_properties(qml_color_tests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QML_IMPORT_PATH=${MD3E_QML_IMPORT_PATH}"
    )
endif()
