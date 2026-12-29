pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    readonly property size caretSize: Qt.size(Appearance.tooltip.caretWidth, Appearance.tooltip.caretHeight)
    readonly property real plainTooltipMaxWidth: Appearance.tooltip.plainMaximumWidth
    readonly property real plainTooltipContainerShape: Appearance.tooltip.radius
    readonly property color plainTooltipContainerColor: Theme.colors.inverseSurface
    readonly property color plainTooltipContentColor: Theme.colors.inverseOnSurface
    readonly property real richTooltipMaxWidth: Appearance.tooltip.maximumWidth
    readonly property real richTooltipContainerShape: Appearance.tooltip.richRadius
    readonly property real spacingBetweenTooltipAndAnchor: Appearance.tooltip.gap

    readonly property Component _richColorsFactory: Component { RichTooltipColors {} }
    function richTooltipColors(overrides = {}) {
        return _richColorsFactory.createObject(null, overrides);
    }
}
