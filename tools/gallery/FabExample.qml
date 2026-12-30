pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

ColumnLayout {
    id: root
    required property QtObject settings
    required property bool extended
    required property var labels
    property int clicks: 0
    function canRelease() { return !clicks; }
    spacing: 16
    Text {
        objectName: root.extended ? "extendedStatus" : "fabStatus"
        text: root.labels[root.settings.size] + " · " + root.labels[root.settings.variant] + " · 已激活 " + root.clicks + " 次"
        color: Theme.colors.onSurfaceVariant
    }
    Rectangle {
        objectName: root.extended ? "extendedPreviewSurface" : "fabPreviewSurface"
        Layout.fillWidth: true
        implicitHeight: 240
        radius: Appearance.rounding.large
        color: Theme.colors.surfaceBright
        Loader {
            id: preview
            anchors.centerIn: parent
            enabled: root.settings.enabled
            LayoutMirroring.enabled: root.extended && root.settings.rtl
            LayoutMirroring.childrenInherit: true
            sourceComponent: root.extended
                ? ({baseline, small, medium: extendedMedium, large: extendedLarge})[root.settings.size]
                : ({fab, medium, large})[root.settings.size]
            onLoaded: {
                item.objectName = root.extended ? "currentExtendedFab" : "currentFloatingActionButton";
                item.containerColor = Qt.binding(() => Theme.colors[root.settings.variant]);
                item.Accessible.name = "新建文档";
                if (root.extended) {
                    item.icon = Qt.binding(() => root.settings.withIcon ? addIcon : null);
                    item.text = title;
                    item.expanded = Qt.binding(() => root.settings.expanded);
                }
            }
        }
    }
    Component { id: addIcon; MaterialSymbol { text: "add" } }
    Component { id: title; Text { text: "新建文档" } }
    Component {
        id: fab
        M.FloatingActionButton {
            onClick: () => ++root.clicks
            MaterialSymbol { text: "add" }
        }
    }
    Component {
        id: medium
        M.MediumFloatingActionButton {
            onClick: () => ++root.clicks
            MaterialSymbol { text: "add" }
        }
    }
    Component {
        id: large
        M.LargeFloatingActionButton {
            onClick: () => ++root.clicks
            MaterialSymbol { text: "add" }
        }
    }
    Component {
        id: baseline
        M.ExtendedFloatingActionButton {
            onClick: () => ++root.clicks
        }
    }
    Component {
        id: small
        M.SmallExtendedFloatingActionButton {
            onClick: () => ++root.clicks
        }
    }
    Component {
        id: extendedMedium
        M.MediumExtendedFloatingActionButton {
            onClick: () => ++root.clicks
        }
    }
    Component {
        id: extendedLarge
        M.LargeExtendedFloatingActionButton {
            onClick: () => ++root.clicks
        }
    }
    M.FilledTonalButton {
        objectName: root.extended ? "extendedFab-expand" : ""
        visible: root.extended
        Layout.alignment: Qt.AlignHCenter
        enabled: root.extended && root.settings.withIcon
        onClick: () => root.settings.expanded = !root.settings.expanded
        Text { text: root.extended && root.settings.expanded ? "收起为图标" : "展开文字" }
    }
    Text {
        Layout.fillWidth: true
        text: root.extended ? "无图标时始终显示文字。" : "标准 56 × 56　·　中型 80 × 80　·　大型 96 × 96"
        color: Theme.colors.onSurfaceVariant
        wrapMode: Text.Wrap
    }
}
