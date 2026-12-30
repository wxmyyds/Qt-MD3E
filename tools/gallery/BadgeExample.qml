pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

ColumnLayout {
    id: root
    required property QtObject settings
    readonly property bool shown: settings.shown && settings.value !== 0
    function canRelease() { return true; }
    spacing: 16
    component Counter: M.Badge {
        id: counter
        required property var value
        visible: value !== 0
        content: value === undefined ? null : label
        Component { id: label; Text { objectName: counter.objectName + "Text"; text: counter.value > 999 ? "999+" : String(counter.value) } }
    }
    Text { text: root.shown ? button.Accessible.description : "无未读通知"; color: Theme.colors.onSurface }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 168
        radius: Appearance.rounding.large
        color: Theme.colors.surfaceBright
        M.TooltipBox {
            anchors.centerIn: parent
            tooltip: M.PlainTooltip { Text { text: "通知" } }
            M.IconButton {
                id: button
                objectName: "badgeHost"
                containerSize: M.IconButtonDefaults.mediumContainerSize()
                Accessible.name: "通知"
                Accessible.description: !root.shown ? "" : root.settings.value === undefined ? "有新通知"
                    : typeof root.settings.value === "number" ? root.settings.value + " 条未读通知" : "状态：" + root.settings.value
                onClick: () => root.settings.shown = false
                M.BadgedBox {
                    LayoutMirroring.enabled: root.settings.rtl
                    badge: Counter { objectName: "currentBadge"; visible: root.shown; value: root.settings.value }
                    MaterialSymbol { text: "notifications"; iconSize: M.IconButtonDefaults.mediumIconSize; color: Theme.colors.onSurfaceVariant }
                }
            }
        }
    }
    Flow {
        Layout.fillWidth: true
        spacing: 12
        Repeater {
            model: [undefined, 1, 12, 999, 1200, "NEW", 0]
            delegate: ColumnLayout {
                id: sample
                required property var modelData
                Item {
                    Layout.fillWidth: true
                    implicitHeight: 24
                    Counter { anchors.centerIn: parent; value: sample.modelData }
                }
                PanelOption {
                    text: sample.modelData === undefined ? "圆点" : String(sample.modelData)
                    objectName: "badge-" + text
                    checked: root.settings.value === sample.modelData
                    onClick: () => {
                        root.settings.value = sample.modelData;
                        root.settings.shown = sample.modelData !== 0;
                    }
                }
            }
        }
    }
}
