import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme

T.AbstractButton {
    id: root

    required text
    property string iconName
    property bool _showLabel: false
    property bool _tooltipEnabled: !_showLabel
    property bool _animateSurface: true
    property real _surfaceRadius: effectiveRadius
    property var _sizes: Appearance.fab.sizes
    property string size: "medium"
    property string variant: "primaryContainer"
    property real iconSize: -1
    property color containerColor: defaultContainerColor
    property color contentColor: defaultContentColor
    property color stateLayerColor: contentColor
    property color rippleColor: contentColor
    property color focusIndicatorColor: Theme.colors.secondary
    property color shadowColor: Theme.colors.shadow
    property bool embedded: false

    readonly property var sizeToken: Object.prototype.hasOwnProperty.call(_sizes, size)
        ? _sizes[size] : null
    readonly property bool valid: text.trim().length > 0 && !/[\r\n\u2028\u2029]/.test(text)
        && (_showLabel || iconName.trim().length > 0) && !!sizeToken
        && !!_palette
    readonly property real effectiveIconSize: sizeToken ? (iconSize > 0 ? iconSize : sizeToken.icon) : 0
    readonly property real effectiveRadius: sizeToken ? sizeToken.radius : 0
    readonly property real fabElevation: embedded || !enabled ? 0 : down ? Appearance.fab.pressedElevation
        : visualFocus ? Appearance.fab.focusedElevation
        : hovered ? Appearance.fab.hoveredElevation : Appearance.fab.restingElevation
    readonly property var _palette: {
        const match = /^(primary|secondary|tertiary)(Container)?$/.exec(variant);
        if (!match)
            return null;
        const set = match[1];
        const on = "on" + set[0].toUpperCase() + set.slice(1);
        return { set, accent: Theme.colors[set], onAccent: Theme.colors[on],
                 container: Theme.colors[set + "Container"], onContainer: Theme.colors[on + "Container"],
                 useContainer: !!match[2] };
    }
    readonly property color defaultContainerColor: !_palette ? "transparent"
        : _palette.useContainer ? _palette.container : _palette.accent
    readonly property color defaultContentColor: !_palette ? "transparent"
        : _palette.useContainer ? _palette.onContainer : _palette.onAccent
    readonly property color effectiveContainerColor: enabled ? containerColor
        : ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.fab.disabledContainerOpacity)
    readonly property color effectiveContentColor: enabled ? contentColor
        : ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.fab.disabledContentOpacity)

    visible: valid
    checkable: false
    implicitHeight: Math.max(Appearance.fab.minimumTarget, sizeToken ? sizeToken.height : 0)
    implicitWidth: implicitHeight
    width: implicitWidth
    height: implicitHeight
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.name: text
    Accessible.role: Accessible.Button
    Accessible.checkable: false
    Keys.forwardTo: [surface]

    Tooltip {
        objectName: "fabTooltip"
        target: root._tooltipEnabled ? root : null
        text: root.text
        placement: "below"
        gap: Appearance.tooltip.gap + surface.focusOutset
    }

    background: ButtonSurface {
        id: surface
        objectName: "fabSurface"
        control: root
        valid: root.valid
        tokens: Appearance.fab
        focusIndicatorColor: root.focusIndicatorColor
        stateLayerColor: root.stateLayerColor
        rippleColor: root.rippleColor
        animateSurface: root._animateSurface
        radius: root._surfaceRadius
        color: root.effectiveContainerColor

        SurfaceShadow {
            objectName: "fabShadow"
            targetElevation: root.fabElevation
            leftCorner: surface.topLeftRadius
            tint: root.shadowColor
            blur: Appearance.fab.shadowBlur * elevation / Appearance.fab.restingElevation
            offsetY: Appearance.fab.shadowOffsetY * elevation / Appearance.fab.restingElevation
        }
    }
}
