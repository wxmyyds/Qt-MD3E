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
    property bool openedOnce: false
    onOpenChanged: if (open) openedOnce = true
    function canRelease() { return !openedOnce; }
    readonly property color initial: Theme.colors[settings.variant]
    readonly property color finalColor: Theme.colors[settings.variant.endsWith("Container")
        ? settings.variant.slice(0, -9) : settings.variant + "Container"]
    spacing: 16
    onVisibleChanged: if (!visible) open = false
    Connections {
        target: root.settings
        function onEnabledChanged() { root.open = false; }
    }
    Text {
        objectName: "fabMenuStatus"
        text: "新建 · " + root.settings.result
        color: Theme.colors.onSurfaceVariant
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: Math.min(540, 192 + root.settings.count * 60)
        radius: Appearance.rounding.large
        color: Theme.colors.surfaceBright
        TapHandler { enabled: root.open; onTapped: root.open = false }
        M.FloatingActionButtonMenu {
            id: menu
            objectName: "currentFabMenu"
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            LayoutMirroring.enabled: root.settings.rtl
            height: Math.min(implicitHeight, parent.height)
            expanded: root.open
            enabled: root.settings.enabled
            Keys.onEscapePressed: root.open = false
            button: M.ToggleFloatingActionButton {
                id: toggle
                objectName: "fabMenuToggle"
                Accessible.name: root.open ? "关闭新建菜单" : "新建"
                checked: root.open
                onCheckedChange: value => root.open = value
                readonly property string suffix: root.settings.size === "medium" ? "Medium" : root.settings.size === "large" ? "Large" : ""
                containerSize: M.ToggleFloatingActionButtonDefaults["containerSize" + suffix]()
                containerCornerRadius: M.ToggleFloatingActionButtonDefaults["containerCornerRadius" + suffix]()
                iconSize: M.ToggleFloatingActionButtonDefaults["iconSize" + suffix]()
                containerColor: M.ToggleFloatingActionButtonDefaults.containerColor(root.initial, root.finalColor)
                iconColor: M.ToggleFloatingActionButtonDefaults.iconColor(Appearance.contentColorFor(root.initial), Appearance.contentColorFor(root.finalColor))
                MaterialSymbol { text: "add"; rotation: 45 * toggle.checkedProgress }
            }
            Repeater {
                model: root.settings.actions.slice(0, root.settings.count)
                delegate: M.FloatingActionButtonMenuItem {
                    id: entry
                    required property var modelData
                    required property int index
                    objectName: "fabMenuAction" + index
                    enabled: modelData.enabled !== false
                    text: Text { text: entry.modelData.text }
                    icon: MaterialSymbol { text: entry.modelData.iconName }
                    containerColor: root.initial
                    onClick: () => {
                        root.settings.result = modelData.text;
                        root.open = false;
                    }
                }
            }
        }
    }
    Text { text: "点击 + 展开，选择操作或按 Esc 关闭。"; color: Theme.colors.onSurfaceVariant }
}
