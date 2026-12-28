pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    enum StrokeCap {
        Round = 0,
        Butt = 1
    }

    readonly property color linearColor: Appearance.progressIndicator.indicatorColor
    readonly property color circularColor: Appearance.progressIndicator.indicatorColor
    readonly property color linearTrackColor: Appearance.progressIndicator.trackColor
    readonly property color circularDeterminateTrackColor: Appearance.progressIndicator.trackColor
    readonly property color circularIndeterminateTrackColor: "transparent"
    readonly property real circularStrokeWidth: Appearance.progressIndicator.activeThickness
    readonly property int linearStrokeCap: ProgressIndicatorDefaults.StrokeCap.Round
    readonly property int circularDeterminateStrokeCap: ProgressIndicatorDefaults.StrokeCap.Round
    readonly property int circularIndeterminateStrokeCap: ProgressIndicatorDefaults.StrokeCap.Round
    readonly property real linearTrackStopIndicatorSize: Appearance.progressIndicator.stopSize
    readonly property real linearIndicatorTrackGapSize: Appearance.progressIndicator.gapSize
    readonly property real circularIndicatorTrackGapSize: Appearance.progressIndicator.gapSize
}
