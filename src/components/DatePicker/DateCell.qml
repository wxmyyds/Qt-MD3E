import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

T.AbstractButton {
    id: root
    required property DateModel calendar
    property bool today: false
    property bool selected: false
    property bool inRange: false
    property bool listItem: false
    property bool yearCell: false
    readonly property Item picker: calendar.picker
    readonly property QtObject metrics: Appearance.datePicker
    readonly property color ink: listItem ? picker.contentColor : selected ? picker.selectedContentColor : today ? picker.accentColor
        : inRange ? picker.rangeContentColor : yearCell ? Theme.colors.onSurfaceVariant : picker.contentColor
    readonly property color feedback: selected || today ? ink : inRange ? Theme.colors.onPrimaryContainer : Theme.colors.onSurfaceVariant
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.Button
    Accessible.selected: selected || inRange
    Accessible.name: text
    implicitWidth: metrics.cell; implicitHeight: metrics.cell
    onDownChanged: down ? ripple.startAt(face.width / 2, face.height / 2) : ripple.finish()
    background: Item {
        Rectangle {
            id: face
            objectName: "dateFace"
            anchors.centerIn: parent
            width: root.listItem ? root.width : root.yearCell ? root.metrics.yearWidth : root.metrics.indicator
            height: root.listItem ? root.height : root.yearCell ? root.metrics.yearHeight : root.metrics.indicator
            radius: root.listItem ? 0 : height / 2
            color: !root.selected ? "transparent" : root.listItem ? Theme.colors.surfaceContainerHighest : root.picker.accentColor
            border.color: root.picker.accentColor
            border.width: root.today && !root.selected ? root.metrics.outlineWidth : 0
            StateLayer {
                objectName: "dateState"
                anchors.fill: parent
                layerRadius: face.radius
                color: root.feedback
                visible: !ripple.active
                hovered: root.hovered; focused: root.visualFocus
            }
            RippleEffect {
                id: ripple
                objectName: "dateRipple"
                anchors.fill: parent
                shapeRadius: face.radius; color: root.feedback
            }
            Rectangle {
                objectName: "dateFocus"
                anchors.fill: parent; anchors.margins: root.listItem ? 1 : -4
                visible: root.visualFocus
                color: "transparent"; radius: root.listItem ? 0 : height / 2
                border.width: root.metrics.focusThickness
                border.color: root.picker.focusIndicatorColor
            }
        }
    }
    contentItem: Text {
        text: root.text; color: root.ink
        opacity: root.enabled ? 1 : root.metrics.disabledOpacity
        font.family: Typography.bodyLarge.family; font.pixelSize: Typography.bodyLarge.pixelSize
        leftPadding: root.listItem ? 48 : 0
        horizontalAlignment: root.listItem ? Text.AlignLeft : Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        Accessible.ignored: true
    }
}
