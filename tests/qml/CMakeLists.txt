function(md3e_add_qml_test module name)
    if(TARGET "${MD3E_TARGET_PREFIX}md3e_${module}")
        set(directory "${CMAKE_CURRENT_SOURCE_DIR}")
        if(module STREQUAL "color")
            set(directory "${directory}/../standalone")
        endif()
        add_test(NAME qml_${name}_tests
            COMMAND Qt6::qmltestrunner -input "${directory}/tst_${name}.qml"
                                       -import "${MD3E_QML_IMPORT_PATH}"
        )
        set_tests_properties(qml_${name}_tests PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
    endif()
endfunction()

md3e_add_qml_test(color color)
md3e_add_qml_test(theme color_theme)
md3e_add_qml_test(theme theme_tokens)
md3e_add_qml_test(animation animation)
md3e_add_qml_test(icons icons)
md3e_add_qml_test(components components)
md3e_add_qml_test(components ripple_effect)
md3e_add_qml_test(components button)
md3e_add_qml_test(components icon_button)
