import QtQuick
import MD3E.Theme

NumberAnimation {
    readonly property QtObject spec: Appearance.animation.expressiveFastSpatial
    duration: spec.duration
    easing.type: spec.type
    easing.bezierCurve: spec.bezierCurve
}
