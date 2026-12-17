qt_add_library(md3e_components SHARED)

qt_add_qml_module(md3e_components
    URI MD3E.Components
    VERSION 1.0
    DEPENDENCIES MD3E.Color MD3E.Theme
    QML_FILES
        README.qml
        StateLayer/StateLayer.qml
)

target_link_libraries(md3e_components PUBLIC
    md3e_color
    md3e_theme
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
)

# Components are added one at a time, each in its own directory, e.g.
#   add_subdirectory(StateLayer)
# and expose their QML files through MD3E.Components or a dedicated target.
