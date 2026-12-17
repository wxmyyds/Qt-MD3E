qt_add_library(md3e_animation SHARED)

set_source_files_properties(Motion.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(md3e_animation
    URI MD3E.Animation
    VERSION 1.0
    QML_FILES
        Motion.qml
)

target_link_libraries(md3e_animation PUBLIC md3e_theme Qt6::Qml Qt6::Quick)
