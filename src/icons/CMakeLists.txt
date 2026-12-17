qt_add_library(md3e_icons SHARED)

qt_add_qml_module(md3e_icons
    URI MD3E.Icons
    VERSION 1.0
    QML_FILES
        MaterialSymbol.qml
)

target_link_libraries(md3e_icons PUBLIC Qt6::Qml Qt6::Quick)
