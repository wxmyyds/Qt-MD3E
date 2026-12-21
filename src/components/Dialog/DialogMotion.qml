import QtQuick
import MD3E.Theme

NumberAnimation {
    property bool spatial: false
    readonly property QtObject spec: spatial ? Appearance.animation.expressiveFastSpatial : Appearance.animation.expressiveFastEffects
    duration: spatial ? Appearance.dialog.spatialDuration : Appearance.dialog.duration
    easing.type: spec.type
    easing.bezierCurve: spec.bezierCurve
}
