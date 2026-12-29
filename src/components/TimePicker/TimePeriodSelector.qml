pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

Item {
    id: root
    required property TimePickerState state
    property bool horizontal: false
    property real selectedCorner: Appearance.shapes.large
    property real unselectedCorner: Appearance.shapes.full
    property color borderColor: "transparent"
    property color selectedContainerColor: Theme.colors.primaryContainer
    property color unselectedContainerColor: Theme.colors.surfaceContainerLowest
    property color selectedContentColor: Theme.colors.onPrimaryContainer
    property color unselectedContentColor: Theme.colors.onSurfaceVariant

    readonly property bool _vibrant: Qt.colorEqual(borderColor, "transparent")
    implicitWidth: horizontal ? 216 : (_vibrant ? 56 : 52)
    implicitHeight: horizontal ? 40 : (parent ? Math.min(120, Math.max(80, implicitHeightTarget)) : 96)
    property real implicitHeightTarget: 120

    Rectangle {
        visible: !root._vibrant
        anchors.fill: parent
        radius: Appearance.shapes.small
        color: "transparent"
        border.width: 1
        border.color: root.borderColor
    }

    component PeriodBtn: T.AbstractButton {
        id: btn
        required property bool afternoon
        readonly property bool selected: root.state ? (root.state.isPm === afternoon) : false
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        text: afternoon ? "PM" : "AM"
        Accessible.role: Accessible.RadioButton
        Accessible.checkable: true
        Accessible.checked: selected
        Accessible.name: text
        HoverHandler { enabled: btn.enabled; cursorShape: Qt.PointingHandCursor }
        onClicked: {
            if (!root.state || selected) return;
            const h12 = root.state.hour % 12;
            root.state.hour = afternoon ? (h12 + 12) : h12;
        }
        onPressed: pRipple.startAt(width / 2, height / 2)
        onReleased: pRipple.finish()
        onCanceled: pRipple.clear()

        readonly property real r: root._vibrant
            ? Math.min(height / 2, selected ? root.selectedCorner : root.unselectedCorner)
            : (root.horizontal ? 0 : 0)

        background: Rectangle {
            topLeftRadius: root._vibrant ? btn.r : (root.horizontal ? (btn.afternoon ? 0 : 8) : (btn.afternoon ? 0 : 8))
            topRightRadius: root._vibrant ? btn.r : (root.horizontal ? (btn.afternoon ? 8 : 0) : (btn.afternoon ? 0 : 8))
            bottomLeftRadius: root._vibrant ? btn.r : (root.horizontal ? (btn.afternoon ? 0 : 8) : (btn.afternoon ? 8 : 0))
            bottomRightRadius: root._vibrant ? btn.r : (root.horizontal ? (btn.afternoon ? 8 : 0) : (btn.afternoon ? 8 : 0))
            color: btn.selected ? root.selectedContainerColor : root.unselectedContainerColor

            Behavior on topLeftRadius {
                NumberAnimation {
                    duration: Appearance.fastSpatial.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Appearance.fastSpatial.curve
                }
            }
            Behavior on topRightRadius {
                NumberAnimation {
                    duration: Appearance.fastSpatial.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Appearance.fastSpatial.curve
                }
            }
            Behavior on bottomLeftRadius {
                NumberAnimation {
                    duration: Appearance.fastSpatial.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Appearance.fastSpatial.curve
                }
            }
            Behavior on bottomRightRadius {
                NumberAnimation {
                    duration: Appearance.fastSpatial.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Appearance.fastSpatial.curve
                }
            }

            StateLayer {
                anchors.fill: parent
                topLeftRadius: parent.topLeftRadius
                topRightRadius: parent.topRightRadius
                bottomRightRadius: parent.bottomRightRadius
                bottomLeftRadius: parent.bottomLeftRadius
                hovered: btn.hovered
                focused: btn.visualFocus
                color: btn.selected ? root.selectedContentColor : root.unselectedContentColor
            }
            RippleEffect {
                id: pRipple
                anchors.fill: parent
                topLeftRadius: parent.topLeftRadius
                topRightRadius: parent.topRightRadius
                bottomRightRadius: parent.bottomRightRadius
                bottomLeftRadius: parent.bottomLeftRadius
                color: btn.selected ? root.selectedContentColor : root.unselectedContentColor
            }
        }

        contentItem: Text {
            text: btn.text
            color: btn.selected ? root.selectedContentColor : root.unselectedContentColor
            font.family: Typography.titleMedium.family
            font.pixelSize: Typography.titleMedium.pixelSize
            font.weight: Typography.titleMedium.weight
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            Accessible.ignored: true
        }
    }

    PeriodBtn {
        id: amBtn
        objectName: "timePeriodAM"
        afternoon: false
        x: 0
        y: 0
        width: root.horizontal ? (root.width - (root._vibrant ? 8 : 0)) / 2 : root.width
        height: root.horizontal ? root.height : (root.height - (root._vibrant ? 8 : 0)) / 2
    }

    Rectangle {
        visible: !root._vibrant
        x: root.horizontal ? root.width / 2 : 0
        y: root.horizontal ? 0 : root.height / 2
        width: root.horizontal ? 1 : root.width
        height: root.horizontal ? root.height : 1
        color: root.borderColor
    }

    PeriodBtn {
        id: pmBtn
        objectName: "timePeriodPM"
        afternoon: true
        x: root.horizontal ? (root.width - width) : 0
        y: root.horizontal ? 0 : (root.height - height)
        width: amBtn.width
        height: amBtn.height
    }
}
