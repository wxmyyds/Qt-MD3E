import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme
import MD3E.Icons

T.AbstractButton {
    id: root

    required text
    required property string iconName
    property string selectedIconName: ""
    property string variant: "filled"
    property string shape: "round"
    property string size: "small"
    property string widthOption: "uniform"
    property real iconSize: -1
    property real iconFill: checkable && !checked ? 0 : 1
    property real iconRotation: 0
    property color containerColor: defaultContainerColor
    property color contentColor: defaultContentColor
    property color stateLayerColor: contentColor
    property color rippleColor: contentColor
    property color outlineColor: Theme.colors.outlineVariant
    property color focusIndicatorColor: Theme.colors.secondary

    readonly property bool selected: checkable && checked
    readonly property string effectiveIconName: selected && selectedIconName.length > 0 ? selectedIconName : iconName
    readonly property bool isFilled: variant === "filled"
    readonly property bool isTonal: variant === "tonal"
    readonly property bool isOutlined: variant === "outlined"
    readonly property bool isStandard: variant === "standard"
    readonly property bool hasOutline: isOutlined && !selected
    readonly property var sizeToken: Object.prototype.hasOwnProperty.call(Appearance.iconButton.sizes, size)
        ? Appearance.iconButton.sizes[size] : null
    readonly property real containerWidth: sizeToken && Object.prototype.hasOwnProperty.call(sizeToken.widths, widthOption)
        ? sizeToken.widths[widthOption] : 0
    readonly property real containerHeight: sizeToken ? sizeToken.height : 0
    readonly property bool valid: text.trim().length > 0 && iconName.trim().length > 0 && effectiveIconName.trim().length > 0
        && (isFilled || isTonal || isOutlined || isStandard) && (shape === "round" || shape === "square")
        && containerWidth > 0 && containerHeight > 0
    readonly property real effectiveIconSize: !sizeToken ? 0 : iconSize > 0 ? iconSize : sizeToken.icon
    readonly property real effectiveRadius: !sizeToken ? 0 : enabled && down ? sizeToken.pressed
        : surface.toolbar && (isStandard || isTonal) ? Math.min(surface.width, surface.height) / 2
        : (shape === "square") !== selected ? sizeToken.square : Math.min(surface.width, surface.height) / 2
    readonly property color defaultContainerColor: {
        if (surface.toolbar && (isStandard || isTonal))
            return selected ? surface.toolbar.selectedContainerColor : "transparent";
        if (isFilled)
            return checkable && !selected ? Theme.colors.surfaceContainer : Theme.colors.primary;
        if (isTonal)
            return selected ? Theme.colors.secondary : Theme.colors.secondaryContainer;
        return isOutlined && selected ? Theme.colors.inverseSurface : "transparent";
    }
    readonly property color defaultContentColor: {
        if (surface.toolbar && (isStandard || isTonal))
            return selected ? surface.toolbar.selectedContentColor : surface.toolbar.contentColor;
        if (isFilled && (!checkable || selected))
            return Theme.colors.onPrimary;
        if (isTonal)
            return selected ? Theme.colors.onSecondary : Theme.colors.onSecondaryContainer;
        if (isOutlined && selected)
            return Theme.colors.inverseOnSurface;
        return isStandard && selected ? Theme.colors.primary : Theme.colors.onSurfaceVariant;
    }
    readonly property color effectiveContainerColor: enabled ? containerColor
        : isStandard || hasOutline ? "transparent"
        : ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContainerOpacity)
    readonly property color effectiveContentColor: enabled ? contentColor
        : ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContentOpacity)

    visible: valid
    implicitWidth: Math.max(Appearance.iconButton.minimumTarget, containerWidth)
    implicitHeight: Math.max(Appearance.iconButton.minimumTarget, containerHeight)
    width: implicitWidth
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    padding: 0
    leftInset: surface.slot ? surface.slot.leftInset : Math.max(0, (width - containerWidth) / 2)
    rightInset: surface.slot ? surface.slot.rightInset : leftInset
    topInset: Math.max(0, (height - containerHeight) / 2)
    bottomInset: topInset
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.name: text
    Accessible.role: Accessible.Button
    Accessible.checkable: checkable
    Accessible.checked: selected

    Keys.forwardTo: [surface]

    Tooltip {
        objectName: "iconButtonTooltip"
        target: root
        text: root.text
        gap: Appearance.tooltip.gap + surface.focusOutset - root.topInset
    }

    background: ButtonSurface {
        id: surface
        objectName: "iconButton"
        control: root
        valid: root.valid
        tokens: Appearance.iconButton
        preferredWidth: root.containerWidth
        minimumContentWidth: root.effectiveIconSize
        focusIndicatorColor: root.focusIndicatorColor
        stateLayerColor: root.stateLayerColor
        rippleColor: root.rippleColor
        radius: root.effectiveRadius
        color: root.effectiveContainerColor
        border.width: root.hasOutline && root.sizeToken ? root.sizeToken.outline : 0
        border.color: root.enabled ? root.outlineColor : Theme.colors.outlineVariant
    }

    contentItem: MaterialSymbol {
        text: root.effectiveIconName
        textFormat: Text.PlainText
        iconSize: root.effectiveIconSize
        fill: root.iconFill
        rotation: root.iconRotation
        color: root.effectiveContentColor
        Accessible.ignored: true
    }
}
