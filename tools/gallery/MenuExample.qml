pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

ColumnLayout {
    id: root
    required property QtObject settings
    property bool open: false
    spacing: 16
    onVisibleChanged: if (!visible) open = false
    Flow {
        Layout.fillWidth: true
        spacing: 8
        Repeater {
            model: root.settings.examples
            delegate: PanelOption {
                required property var modelData
                required property int index
                objectName: "menu-example-" + modelData.key
                text: modelData.label
                checked: root.settings.exampleIndex === index
                onClick: () => root.settings.exampleIndex = index
            }
        }
    }
    Rectangle {
        id: area
        objectName: "menuArea"
        Layout.fillWidth: true
        implicitHeight: 280
        radius: Appearance.rounding.large
        color: Theme.colors.surfaceBright
        Item {
            id: anchor
            anchors.horizontalCenter: parent.horizontalCenter
            y: 24
            width: trigger.width
            height: trigger.height
            LayoutMirroring.enabled: root.settings.rtl
            LayoutMirroring.childrenInherit: true
            M.Button {
                id: trigger
                objectName: "menuTrigger"
                onClick: () => { menu.offset = Qt.point(0, 4); root.open = true; }
                Keys.onDownPressed: onClick()
                Keys.onUpPressed: onClick()
                Text { text: root.settings.example.title }
                MaterialSymbol { text: "arrow_drop_down" }
            }
            ExampleMenu {
                id: menu
                objectName: "currentMenu"
                expanded: root.open
                entries: root.settings.example.items
                mode: root.settings.example.mode
                vibrant: root.settings.variant === "vibrant"
                onDismissRequest: () => root.open = false
                onPicked: label => status.text = "最近操作 · " + label
            }
        }
        Text {
            anchors.centerIn: parent
            text: "点击按钮或在此区域右键打开菜单"
            color: Theme.colors.onSurfaceVariant
            visible: !root.open
        }
        TapHandler {
            acceptedButtons: Qt.RightButton
            onTapped: point => {
                const pos = area.mapToItem(anchor, point.position);
                menu.offset = Qt.point(root.settings.rtl ? anchor.width - pos.x : pos.x, pos.y - anchor.height);
                root.open = true;
            }
        }
    }
    Text {
        id: status
        Layout.fillWidth: true
        objectName: "menuStatus"
        text: "尚未选择"
        wrapMode: Text.Wrap
        color: Theme.colors.onSurface
    }
}
