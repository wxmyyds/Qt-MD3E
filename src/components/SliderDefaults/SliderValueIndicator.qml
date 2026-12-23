import QtQuick
import MD3E.Theme

Rectangle {
    id: root

    property string text: ""
    property bool shown: false

    readonly property QtObject _spec: Appearance.slider

    implicitWidth: Math.max(_spec.valueIndicatorWidth, label.implicitWidth + 24)
    implicitHeight: _spec.valueIndicatorHeight
    width: implicitWidth
    height: implicitHeight
    radius: height / 2
    color: _spec.valueIndicatorColor
    antialiasing: true

    visible: opacity > 0.01
    opacity: shown ? 1 : 0
    scale: shown ? 1 : 0.85
    transformOrigin: Item.Bottom

    Behavior on opacity {
        enabled: root._spec.motion.duration > 0
        NumberAnimation {
            duration: root._spec.motion.duration
            easing.type: root._spec.motion.type
            easing.bezierCurve: root._spec.motion.bezierCurve
        }
    }
    Behavior on scale {
        enabled: root._spec.motion.duration > 0
        NumberAnimation {
            duration: root._spec.motion.duration
            easing.type: root._spec.motion.type
            easing.bezierCurve: root._spec.motion.bezierCurve
        }
    }

    Text {
        id: label
        objectName: "sliderValueIndicatorText"
        anchors.centerIn: parent
        text: root.text
        color: root._spec.valueIndicatorTextColor
        font.family: root._spec.valueIndicatorFont.family
        font.pixelSize: root._spec.valueIndicatorFont.pixelSize
        font.weight: root._spec.valueIndicatorFont.weight
        font.letterSpacing: root._spec.valueIndicatorFont.letterSpacing
        renderType: Text.NativeRendering
    }
}
