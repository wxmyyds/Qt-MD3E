import QtQuick
import QtQuick.Layouts
import MD3E.Theme

Item {
    id: root
    required property SearchBarState state
    required property Component inputField
    property real shape: Appearance.search.barHeight / 2
    property real tonalElevation: 0
    property real shadowElevation: 0
    readonly property SearchBarDefaults.Colors colors: SearchBarDefaults.Colors {}
    implicitWidth: Appearance.search.minWidth
    implicitHeight: Appearance.search.barHeight
    Layout.maximumWidth: Appearance.search.maxWidth
    Binding { target: root.state; property: "_bar"; value: root }
    readonly property bool _available: enabled && visible && !!Window.window && !!field.item?.enabled
    on_AvailableChanged: if (!_available && state._present) state.snapTo(0)
    function _restoreFocus() {
        if (_available) field.item.forceActiveFocus(Qt.OtherFocusReason);
    }
    SearchSurface {
        anchors.centerIn: parent
        width: Math.min(parent.width, Appearance.search.maxWidth)
        height: parent.height
        radius: root.shape
        baseColor: root.colors.containerColor
        tonalElevation: root.tonalElevation
        shadowElevation: root.shadowElevation
        visible: !root.state._present
        Loader {
            id: field
            anchors.fill: parent
            sourceComponent: root.inputField
        }
    }
}
