pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

ColumnLayout {
    id: root
    required property QtObject settings
    function canRelease() { return true; }
    spacing: 16
    QtObject {
        id: interactions
        property bool hovered: false
        property bool focused: false
        property bool pressed: false
        readonly property bool dragged: root.settings.dragged
    }
    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: !root.settings.enabled ? "卡片已禁用，不响应操作" : root.settings.dragged ? "拖动状态预览"
            : root.settings.clickable ? "点击整张卡片，或聚焦后按空格或回车" : "卡片仅承载内容，请点击卡内按钮"
        color: Theme.colors.onSurfaceVariant
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: preview.implicitHeight + 64
        radius: Appearance.rounding.large
        color: Theme.colors.surfaceBright
        Loader {
            id: preview
            anchors.centerIn: parent
            width: Math.max(0, Math.min(360, parent.width - 48))
            sourceComponent: ({filled, elevated, outlined})[root.settings.variant]
            LayoutMirroring.enabled: root.settings.rtl
            LayoutMirroring.childrenInherit: true
            enabled: root.settings.enabled
            onLoaded: {
                item.objectName = "currentCard";
                item.Accessible.name = "查看湖畔徒步行程";
                item.interactionSource = interactions;
                item.onClick = Qt.binding(() => root.settings.clickable ? root.activate : null);
            }
        }
    }
    function activate() { if (!settings.dragged) settings.activate("整卡"); }
    Component { id: filled; M.Card { Trip {} } }
    Component { id: elevated; M.ElevatedCard { Trip {} } }
    Component { id: outlined; M.OutlinedCard { Trip {} } }
    component Trip: ColumnLayout {
        Layout.margins: 16
        Layout.fillWidth: true
        spacing: 12
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 96
            radius: Appearance.rounding.small
            color: Theme.colors.tertiaryContainer
            MaterialSymbol { anchors.centerIn: parent; iconSize: 48; text: "landscape"; color: Theme.colors.onTertiaryContainer }
        }
        Text { text: "湖畔徒步"; color: Theme.colors.onSurface; font.pixelSize: Typography.titleLarge.pixelSize }
        Text {
            Layout.fillWidth: true
            text: "周六上午 9:00 从北门出发，沿湖步道全程约 6 公里。"
            color: Theme.colors.onSurfaceVariant
            font.pixelSize: Typography.bodyMedium.pixelSize
            wrapMode: Text.Wrap
        }
        M.Button {
            objectName: "cardDetails"
            Layout.alignment: Qt.AlignRight
            visible: !root.settings.clickable
            enabled: !root.settings.dragged
            onClick: () => root.settings.activate("卡内按钮")
            Text { text: "查看行程" }
        }
    }
    Text { objectName: "cardStatus"; text: root.settings.result; color: Theme.colors.onSurfaceVariant }
}
