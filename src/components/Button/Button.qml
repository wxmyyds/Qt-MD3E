import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme
import MD3E.Icons

T.Button {
    id: root

    required text
    property bool _iconOnly: false
    property real _iconRotation: 0
    property alias _surface: surface
    property string variant: "filled"
    property string size: "small"
    property string shape: "round"
    property string iconName: ""
    property real fontSize: -1
    property real iconSize: -1
    property color containerColor: defaultContainerColor
    property color contentColor: defaultContentColor
    property color stateLayerColor: contentColor
    property color rippleColor: contentColor
    property color outlineColor: Theme.colors.outlineVariant
    property color focusIndicatorColor: Theme.colors.secondary
    property color shadowColor: Theme.colors.shadow

    readonly property var sizeToken: Object.prototype.hasOwnProperty.call(Appearance.button.sizes, size)
        ? Appearance.button.sizes[size] : null
    readonly property bool isElevated: variant === "elevated"
    readonly property bool isFilled: variant === "filled"
    readonly property bool isTonal: variant === "tonal"
    readonly property bool isOutlined: variant === "outlined"
    readonly property bool isText: variant === "text"
    readonly property bool selected: checkable && checked
    readonly property bool valid: Number.isFinite(contentPadding) && contentPadding >= 0
        && text.trim().length > 0 && !/[\r\n\u2028\u2029]/.test(text) && !(isText && checkable)
        && (isElevated || isFilled || isTonal || isOutlined || isText)
        && (shape === "round" || shape === "square") && !!sizeToken
    readonly property bool showIcon: valid && iconName.trim().length > 0
    property real elevation: {
        if (!enabled)
            return 0;
        const lifted = !surface.group && hovered && !down && !visualFocus;
        if (isElevated)
            return lifted ? Appearance.button.hoveredElevation : Appearance.button.restingElevation;
        // Only the toggle variant of filled has a visible hover shadow in the state diagrams.
        return lifted && (isTonal || (isFilled && checkable)) ? Appearance.button.restingElevation : 0;
    }
    readonly property real effectiveFontSize: !sizeToken ? 0 : fontSize > 0 ? fontSize : sizeToken.font.pixelSize
    readonly property real effectiveIconSize: !sizeToken ? 0 : iconSize > 0 ? iconSize : sizeToken.icon
    property real contentPadding: sizeToken ? sizeToken.padding : 0
    readonly property real contentSpacing: sizeToken ? sizeToken.gap : 0
    readonly property real containerHeight: sizeToken ? Math.max(sizeToken.height, contentItem.implicitHeight) : 0
    readonly property real effectiveRadius: !sizeToken ? 0 : enabled && down ? sizeToken.pressed
        : (shape === "square") !== selected ? sizeToken.square : surface.height / 2
    readonly property bool hasOutline: isOutlined && !selected
    readonly property color defaultContainerColor: {
        if (isElevated)
            return selected ? Theme.colors.primary : Theme.colors.surfaceContainerLow;
        if (isFilled)
            return checkable && !selected ? Theme.colors.surfaceContainer : Theme.colors.primary;
        if (isTonal)
            return selected ? Theme.colors.secondary : Theme.colors.secondaryContainer;
        return isOutlined && selected ? Theme.colors.inverseSurface : "transparent";
    }
    readonly property color defaultContentColor: {
        if (surface.toolbar && isText) return surface.toolbar.contentColor;
        if (isText || (isElevated && !selected))
            return Theme.colors.primary;
        if (isTonal)
            return selected ? Theme.colors.onSecondary : Theme.colors.onSecondaryContainer;
        if (isOutlined && selected)
            return Theme.colors.inverseOnSurface;
        if (isOutlined || (isFilled && checkable && !selected))
            return Theme.colors.onSurfaceVariant;
        return Theme.colors.onPrimary;
    }
    readonly property color effectiveContainerColor: enabled ? containerColor
        : hasOutline ? "transparent"
        : ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.button.disabledContainerOpacity)
    readonly property color effectiveContentColor: enabled ? contentColor
        : ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.button.disabledContentOpacity)
    readonly property color effectiveOutlineColor: enabled ? outlineColor : Theme.colors.outlineVariant

    visible: valid
    implicitHeight: Math.max(Appearance.button.minimumTarget, containerHeight)
    property real _minimumWidth: checkable ? Appearance.button.minimumTarget : Appearance.button.minWidth
    implicitWidth: Math.max(Appearance.button.minimumTarget, _minimumWidth, contentItem.implicitWidth + leftPadding + rightPadding)
    width: implicitWidth
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    padding: 0
    leftPadding: contentPadding
    rightPadding: contentPadding
    leftInset: surface.slot ? surface.slot.leftInset : 0
    rightInset: surface.slot ? surface.slot.rightInset : 0
    topInset: Math.max(0, (height - containerHeight) / 2)
    bottomInset: topInset
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.name: text
    Accessible.role: Accessible.Button
    Accessible.checkable: checkable
    Accessible.checked: selected

    Keys.forwardTo: [surface]

    background: ButtonSurface {
        id: surface
        objectName: "button"
        control: root
        valid: root.valid
        tokens: Appearance.button
        focusIndicatorColor: root.focusIndicatorColor
        stateLayerColor: root.stateLayerColor
        rippleColor: root.rippleColor
        radius: root.effectiveRadius
        color: root.effectiveContainerColor
        border.width: root.hasOutline && root.sizeToken ? root.sizeToken.outline : 0
        border.color: root.effectiveOutlineColor

        SurfaceShadow {
            objectName: "buttonShadow"
            targetElevation: root.enabled ? root.elevation : 0
            leftCorner: surface.topLeftRadius
            rightCorner: surface.topRightRadius
            tint: root.shadowColor
        }
    }

    contentItem: Item {
        implicitWidth: root._iconOnly ? root.effectiveIconSize
            : label.implicitWidth + (root.showIcon ? root.effectiveIconSize + root.contentSpacing : 0)
        implicitHeight: Math.max(root._iconOnly ? 0 : label.implicitHeight, root.showIcon ? root.effectiveIconSize : 0)

        RowLayout {
            anchors.centerIn: parent
            spacing: root.contentSpacing

            MaterialSymbol {
                objectName: "buttonIcon"
                visible: root.showIcon
                rotation: root._iconRotation
                Layout.alignment: Qt.AlignVCenter
                Layout.preferredWidth: root.effectiveIconSize
                text: root.showIcon ? root.iconName : ""
                iconSize: root.effectiveIconSize
                fill: root.checkable && !root.checked ? 0 : 1
                color: root.effectiveContentColor
                Accessible.ignored: true
            }

            Text {
                id: label
                visible: !root._iconOnly
                objectName: "buttonLabel"
                Layout.alignment: Qt.AlignVCenter
                text: root.text
                textFormat: Text.PlainText
                wrapMode: Text.NoWrap
                color: root.effectiveContentColor
                font.family: root.sizeToken ? root.sizeToken.font.family : ""
                font.pixelSize: Math.max(1, root.effectiveFontSize)
                font.weight: root.sizeToken ? root.sizeToken.font.weight : Font.Normal
                font.letterSpacing: root.sizeToken ? root.sizeToken.font.letterSpacing : 0
                Accessible.ignored: true
            }
        }
    }
}
