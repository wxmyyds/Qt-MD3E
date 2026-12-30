import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    function canRelease() { return true; }
    spacing: 16
    LayoutMirroring.enabled: settings.rtl
    LayoutMirroring.childrenInherit: true

    component Label: Text {
        Layout.fillWidth: true
        font.family: Typography.bodyLarge.family
        font.pixelSize: Typography.bodyLarge.pixelSize
        font.weight: Typography.bodyLarge.weight
        color: Theme.colors.onSurface
        opacity: enabled ? 1 : 0.38
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        Accessible.ignored: true
    }

    Text {
        Layout.fillWidth: true
        text: "通知设置"
        font.family: Typography.titleMedium.family
        font.pixelSize: Typography.titleMedium.pixelSize
        font.weight: Typography.titleMedium.weight
        color: Theme.colors.onSurface
        horizontalAlignment: Text.AlignLeft
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: options.implicitHeight + 32
        color: example.backdrop
        radius: 24
        ColumnLayout {
            id: options
            anchors.centerIn: parent
            width: parent.width - 32
            spacing: 8
            enabled: example.settings.enabled
            RowLayout {
                Layout.fillWidth: true
                Label { id: notificationsLabel; text: "允许通知" }
                M.Switch {
                    objectName: "notificationSwitch"
                    Accessible.name: notificationsLabel.text
                    checked: example.settings.checked
                    onCheckedChange: value => example.settings.checked = value
                }
            }
            RowLayout {
                Layout.fillWidth: true
                enabled: example.settings.checked
                Label { id: soundLabel; text: "提示音" }
                M.Switch {
                    objectName: "soundSwitch"
                    Accessible.name: soundLabel.text
                    checked: example.settings.sound
                    onCheckedChange: value => example.settings.sound = value
                    thumbContent: checked ? checkIcon : null
                    Component {
                        id: checkIcon
                        MaterialSymbol { objectName: "soundIcon"; text: "check" }
                    }
                }
            }
            T.Switch {
                id: vibrationRow
                objectName: "vibrationRow"
                Layout.fillWidth: true
                implicitHeight: Math.max(Appearance.switchControl.minimumTarget, implicitIndicatorHeight, implicitContentHeight)
                enabled: example.settings.checked
                text: "振动"
                Accessible.name: text
                checked: example.settings.vibrate
                hoverEnabled: true
                PointHandler {
                    onActiveChanged: if (active) vibrationRow.focusReason = Qt.MouseFocusReason
                }
                onToggled: example.settings.vibrate = checked
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                        vibrationRow.focusReason = Qt.TabFocusReason;
                    if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter) return;
                    event.accepted = true;
                    if (!event.isAutoRepeat) click();
                }
                leftPadding: mirrored ? implicitIndicatorWidth + 8 : 0
                rightPadding: mirrored ? 0 : implicitIndicatorWidth + 8
                contentItem: Label {
                    text: vibrationRow.text
                }
                indicator: M.Switch {
                    objectName: "vibrationSwitch"
                    x: vibrationRow.mirrored ? 0 : vibrationRow.width - width
                    Accessible.name: vibrationRow.text
                    anchors.verticalCenter: parent.verticalCenter
                    checked: vibrationRow.checked
                    onCheckedChange: null
                    interactionSource: QtObject {
                        readonly property bool hovered: vibrationRow.hovered
                        readonly property bool focused: vibrationRow.visualFocus
                        readonly property bool pressed: vibrationRow.down
                    }
                    thumbContent: MaterialSymbol {
                        objectName: "vibrationIcon"
                        text: vibrationRow.checked ? "check" : "close"
                    }
                }
            }
        }
    }
    Text {
        Layout.fillWidth: true
        text: example.settings.checked ? "更改立即生效。" : "通知已关闭，提示音和振动设置已保留。"
        font.family: Typography.bodyMedium.family
        font.pixelSize: Typography.bodyMedium.pixelSize
        color: Theme.colors.onSurfaceVariant
        horizontalAlignment: Text.AlignLeft
        wrapMode: Text.Wrap
    }
}
