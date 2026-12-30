import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    property int notificationChoice: 0
    function canRelease() { return notificationChoice === 0; }
    readonly property var sortLabels: ["相关度", "最近更新", "最多收藏"]
    spacing: 16
    LayoutMirroring.enabled: settings.rtl
    LayoutMirroring.childrenInherit: true

    component Caption: Text {
        Layout.fillWidth: true
        font.family: Typography.titleMedium.family
        font.pixelSize: Typography.titleMedium.pixelSize
        font.weight: Typography.titleMedium.weight
        color: Theme.colors.onSurface
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignLeft
    }
    component Label: Text {
        color: Theme.colors.onSurface
        font.family: Typography.bodyLarge.family
        font.pixelSize: Typography.bodyLarge.pixelSize
        font.weight: Typography.bodyLarge.weight
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        Accessible.ignored: true
    }
    Caption { id: sortTitle; text: "排序方式" }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: options.implicitHeight + 32
        color: example.backdrop
        radius: 24
        Column {
            id: options
            anchors.centerIn: parent
            width: parent.width - 32
            enabled: example.settings.enabled
            Accessible.role: Accessible.Grouping
            Accessible.name: sortTitle.text
            Repeater {
                model: example.sortLabels
                M.RadioButton {
                    id: option
                    required property int index
                    required property string modelData
                    objectName: "radioOption-" + index
                    anchors.left: parent.left
                    Accessible.name: modelData
                    selected: example.settings.choice === index
                    enabled: index !== 1 || !example.settings.disableSecond
                    onClick: () => example.settings.choice = index
                    Label {
                        objectName: "radioLabel-" + option.index
                        anchors.left: parent.right
                        anchors.leftMargin: 4
                        height: parent.height
                        width: Math.min(implicitWidth, Math.max(0, options.width - option.width - 4))
                        text: option.modelData
                        opacity: option.enabled ? 1 : Appearance.radioButton.disabledOpacity
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                option.forceActiveFocus(Qt.MouseFocusReason);
                                option.onClick();
                            }
                        }
                    }
                }
            }
        }
    }
    Text {
        objectName: "radioResult"
        Layout.fillWidth: true
        text: example.settings.choice < 0 ? "尚未选择排序方式" : "当前排序：" + example.sortLabels[example.settings.choice]
        font.family: Typography.bodyMedium.family
        font.pixelSize: Typography.bodyMedium.pixelSize
        color: Theme.colors.onSurfaceVariant
        horizontalAlignment: Text.AlignLeft
        wrapMode: Text.Wrap
    }
    Caption { id: notifyTitle; text: "通知范围 · 整行可选" }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: rows.implicitHeight + 32
        color: example.backdrop
        radius: 24
        Column {
            id: rows
            width: parent.width - 32
            anchors.centerIn: parent
            enabled: example.settings.enabled
            Accessible.role: Accessible.Grouping
            Accessible.name: notifyTitle.text
            Repeater {
                id: notifications
                model: ["所有消息", "仅提及我的消息", "不接收通知"]
                T.RadioButton {
                    id: row
                    required property int index
                    required property string modelData
                    objectName: "radioRow-" + index
                    width: rows.width
                    height: Appearance.radioButton.minimumTarget
                    text: modelData
                    checked: example.notificationChoice === index
                    onClicked: example.notificationChoice = index
                    hoverEnabled: true
                    enabled: index !== 1 || !example.settings.disableSecond
                    focusPolicy: checked || (index === 0 && example.settings.disableSecond
                        && notifications.itemAt(1)?.checked) ? Qt.StrongFocus : Qt.ClickFocus
                    Keys.onPressed: event => {
                        const key = event.key;
                        if (![Qt.Key_Left, Qt.Key_Right, Qt.Key_Up, Qt.Key_Down].includes(key)) return;
                        event.accepted = true;
                        const step = key === Qt.Key_Down || (key !== Qt.Key_Up && (key === Qt.Key_Right) !== mirrored) ? 1 : -1;
                        const count = notifications.count;
                        for (let n = 1; n < count; ++n) {
                            const next = notifications.itemAt((index + count + n * step) % count);
                            if (!next.enabled) continue;
                            next.forceActiveFocus(step > 0 ? Qt.TabFocusReason : Qt.BacktabFocusReason);
                            example.notificationChoice = next.index;
                            return;
                        }
                    }
                    leftPadding: mirrored ? 0 : height + 4
                    rightPadding: mirrored ? height + 4 : 0
                    indicator: M.RadioButton {
                        objectName: "radioIndicator-" + row.index
                        x: (row.mirrored ? row.width - row.height : 0) + (row.height - width) / 2
                        anchors.verticalCenter: parent.verticalCenter
                        selected: row.checked
                        onClick: null
                        interactionSource: QtObject {
                            readonly property bool hovered: row.hovered
                            readonly property bool focused: row.visualFocus
                            readonly property bool pressed: row.down
                        }
                    }
                    contentItem: Label {
                        text: row.text
                        opacity: row.enabled ? 1 : Appearance.radioButton.disabledOpacity
                    }
                }
            }
        }
    }
}
