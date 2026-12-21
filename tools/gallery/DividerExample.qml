import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    readonly property QtObject spec: Appearance.divider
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
            + (line.startInset && line.endInset ? "双端缩进" : line.startInset || line.endInset ? "单端缩进" : "通栏")
            + " · " + line.thickness + " dp"
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 144
        radius: 24
        color: example.backdrop
        M.Divider {
            id: line
            objectName: "currentDivider"
            anchors.centerIn: parent
            orientation: example.settings.vertical ? Qt.Vertical : Qt.Horizontal
            width: example.settings.vertical ? implicitWidth : parent.width
            height: example.settings.vertical ? parent.height : implicitHeight
            startInset: example.settings.startInset ? example.spec.inset : 0
            endInset: example.settings.endInset ? example.spec.inset : 0
            thickness: example.settings.thick ? 2 : example.spec.thickness
            color: example.settings.accent ? Theme.colors.primary : example.spec.color
            LayoutMirroring.enabled: example.settings.rtl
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
            M.Divider {
                Layout.fillWidth: true
                Layout.topMargin: example.spec.supportingTextGap
                Layout.bottomMargin: example.spec.margin
                startInset: example.spec.inset
                endInset: example.spec.inset
            }
            Entry { text: "提醒铃声" }
            M.Divider {
                Layout.fillWidth: true
                Layout.topMargin: example.spec.margin
                Layout.bottomMargin: example.spec.margin
            }
            Entry { text: "隐私设置" }
        }
    }
}
