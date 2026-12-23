import QtQuick
import MD3E.Theme

Item {
    id: root

    property bool vertical: false
    property bool pressed: false
    property bool hovered: false
    property bool focused: false
    property bool visualFocus: false
    property int sliderSize: SliderDefaults.XSmall
    property SliderColors colors: SliderColors {}
    property real thumbWidth: vertical ? _handleLength : Appearance.slider.handleWidth
    property real thumbHeight: vertical ? Appearance.slider.handleWidth : _handleLength

    readonly property QtObject _spec: Appearance.slider
    readonly property int _sizeIdx: Math.min(4, Math.max(0, sliderSize))
    readonly property real _handleLength: _spec.handleHeights[_sizeIdx]
    readonly property bool _narrow: enabled && (pressed || visualFocus)
    readonly property real _thickness: (vertical ? thumbHeight : thumbWidth)
        * (_narrow ? _spec.activeHandleWidth / _spec.handleWidth : 1)

    implicitWidth: thumbWidth
    implicitHeight: thumbHeight

    // Keyboard focus ring around the handle.
    Rectangle {
        objectName: "sliderFocusRing"
        visible: root.enabled && root.visualFocus
        anchors.centerIn: handle
        width: handle.width + 2 * (root._spec.focusOffset + root._spec.focusThickness)
        height: handle.height + 2 * (root._spec.focusOffset + root._spec.focusThickness)
        radius: Math.min(width, height) / 2
        color: "transparent"
        border.width: root._spec.focusThickness
        border.color: root._spec.focusColor
        antialiasing: true
    }

    Rectangle {
        id: handle
        objectName: "sliderHandle"
        anchors.centerIn: parent
        width: root.vertical ? root.thumbWidth : root._thickness
        height: root.vertical ? root._thickness : root.thumbHeight
        radius: Math.min(width, height) / 2
        color: root.colors.resolvedThumbColor(root.enabled)
        antialiasing: true

        Behavior on width {
            enabled: !root.vertical && root._spec.motion.duration > 0
            NumberAnimation {
                duration: root._spec.motion.duration
                easing.type: root._spec.motion.type
                easing.bezierCurve: root._spec.motion.bezierCurve
            }
        }
        Behavior on height {
            enabled: root.vertical && root._spec.motion.duration > 0
            NumberAnimation {
                duration: root._spec.motion.duration
                easing.type: root._spec.motion.type
                easing.bezierCurve: root._spec.motion.bezierCurve
            }
        }
    }
}
