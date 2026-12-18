qt_add_library(md3e_components SHARED)

qt_add_qml_module(md3e_components
    URI MD3E.Components
    VERSION 1.0
    DEPENDENCIES MD3E.Color MD3E.Theme MD3E.Icons
    QML_FILES
        README.qml
        Button/Button.qml
        IconButton/IconButton.qml
        RippleEffect/RippleEffect.qml
        StateLayer/StateLayer.qml
)

target_link_libraries(md3e_components PUBLIC
    md3e_color
    md3e_theme
    md3e_icons
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
)

# Each accepted component lives in its own directory under src/components/
# and its QML files are listed in this module's QML_FILES.
