import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    function canRelease() { return true; }
    readonly property QtObject spec: Appearance.divider
    readonly property real startInset: settings.startInset ? spec.inset : 0
    readonly property real endInset: settings.endInset ? spec.inset : 0
    readonly property real lineThickness: settings.thick ? 2 : M.DividerDefaults.thickness
    readonly property color lineColor: settings.accent ? Theme.colors.primary : M.DividerDefaults.color
    spacing: 16

    component Label: Text {
        color: Theme.colors.onSurface
        font.family: Typography.bodyLarge.family
        font.pixelSize: Typography.bodyLarge.pixelSize
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }
    Label {
        text: (example.settings.vertical ? "垂直" : "水平") + "分隔线 · "
            + (example.startInset && example.endInset ? "双端缩进" : example.startInset || example.endInset ? "单端缩进" : "通栏")
            + " · " + example.lineThickness + " dp"
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 144
        radius: 24
        color: example.backdrop
        LayoutMirroring.enabled: example.settings.rtl
        LayoutMirroring.childrenInherit: true
        M.HorizontalDivider {
            objectName: "horizontalDivider"
            visible: !example.settings.vertical
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: example.startInset
            anchors.right: parent.right
            anchors.rightMargin: example.endInset
            thickness: example.lineThickness
            color: example.lineColor
        }
        M.VerticalDivider {
            objectName: "verticalDivider"
            visible: example.settings.vertical
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: example.startInset
            anchors.bottom: parent.bottom
            anchors.bottomMargin: example.endInset
            thickness: example.lineThickness
            color: example.lineColor
        }
    }
    Label { text: "列表中的分隔线" }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: list.implicitHeight + 2 * example.spec.inset
        radius: 24
        color: example.backdrop
        ColumnLayout {
            id: list
            width: parent.width
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0
            LayoutMirroring.enabled: example.settings.rtl
            LayoutMirroring.childrenInherit: true
            component Entry: Label {
                Layout.leftMargin: example.spec.inset
                Layout.rightMargin: example.spec.inset
                horizontalAlignment: Text.AlignLeft
            }
            Entry { text: "活动提醒" }
            Entry {
                text: "活动开始前 15 分钟通知我"
                color: Theme.colors.onSurfaceVariant
                font.pixelSize: Typography.bodyMedium.pixelSize
            }
            M.HorizontalDivider {
                Layout.topMargin: example.spec.supportingTextGap
                Layout.bottomMargin: example.spec.margin
                Layout.leftMargin: example.spec.inset
                Layout.rightMargin: example.spec.inset
            }
            Entry { text: "提醒铃声" }
            M.HorizontalDivider {
                Layout.topMargin: example.spec.margin
                Layout.bottomMargin: example.spec.margin
            }
            Entry { text: "隐私设置" }
        }
    }
}
