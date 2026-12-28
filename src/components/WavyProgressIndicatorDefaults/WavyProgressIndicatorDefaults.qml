pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    readonly property color indicatorColor: Appearance.progressIndicator.indicatorColor
    readonly property color trackColor: Appearance.progressIndicator.trackColor
    readonly property real linearDeterminateWavelength: Appearance.progressIndicator.linearWavelength
    readonly property real linearIndeterminateWavelength: Appearance.progressIndicator.linearIndeterminateWavelength
    readonly property real linearContainerWidth: Appearance.progressIndicator.linearDefaultWidth
    readonly property real linearContainerHeight: 10
    readonly property real linearTrackStopIndicatorSize: Appearance.progressIndicator.stopSize
    readonly property real circularContainerSize: 48
    readonly property real circularWavelength: Appearance.progressIndicator.circularWavelength
    readonly property real linearIndicatorTrackGapSize: Appearance.progressIndicator.gapSize
    readonly property real circularIndicatorTrackGapSize: Appearance.progressIndicator.gapSize
    readonly property var indicatorAmplitude: p => (p <= 0.10 || p >= 0.95) ? 0 : 1
}
