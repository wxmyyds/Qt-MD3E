pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    readonly property LoadingShapes _shapes: LoadingShapes {}

    readonly property real containerWidth: Appearance.loadingIndicator.containerSize
    readonly property real containerHeight: Appearance.loadingIndicator.containerSize
    readonly property real indicatorSize: Appearance.loadingIndicator.indicatorSize
    readonly property real containerShape: Appearance.shapes.full
    readonly property color indicatorColor: Appearance.loadingIndicator.indicatorColor
    readonly property color containedIndicatorColor: Appearance.loadingIndicator.containedIndicatorColor
    readonly property color containedContainerColor: Appearance.loadingIndicator.containedContainerColor
}
