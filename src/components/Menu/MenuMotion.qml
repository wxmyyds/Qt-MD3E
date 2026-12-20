import QtQuick

NumberAnimation {
    required property QtObject spec
    duration: spec.duration
    easing.type: Easing.BezierSpline
    easing.bezierCurve: spec.curve
}
