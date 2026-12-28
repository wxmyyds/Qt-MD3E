pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Icons
import MD3E.Theme

T.AbstractButton {
    id: root

    required property bool selected
    required property var onClick
    required property Component label

    property Component leadingIcon: null
    property Component _avatar: null
    property Component trailingIcon: null
    property ChipShapes shapes: FilterChipDefaults.shapes()
    property SelectableChipColors colors: FilterChipDefaults.tonalFilterChipColors()
    property SelectableChipElevation elevation: FilterChipDefaults.filterChipElevation()
    property var border: FilterChipDefaults.filterChipBorder(enabled, selected)
    property QtObject interactionSource: null

    property var horizontalArrangement: FilterChipDefaults.horizontalArrangement(_hasLeading, _hasTrailing)
    property var contentPadding: FilterChipDefaults.contentPadding
    readonly property QtObject _spec: Appearance.chip
    readonly property bool _hasAvatar: _avatar !== null
    readonly property bool _hasLeading: _hasAvatar || leadingIcon !== null
    readonly property bool _hasTrailing: trailingIcon !== null
    readonly property real _leadingSize: _hasAvatar ? _spec.avatarSize : _spec.iconSize
    readonly property real _startGap: horizontalArrangement.leadingSpacing
    readonly property real _endGap: horizontalArrangement.trailingSpacing
    readonly property real _startPad: contentPadding.start + (_hasLeading ? 0 : _startGap)
    readonly property real _endPad: contentPadding.end + (_hasTrailing ? 0 : _endGap)
    readonly property bool _hovered: enabled && hovered
    readonly property bool _focused: enabled && visualFocus
    readonly property bool _pressed: enabled && down
    readonly property bool _dragged: enabled && !!interactionSource?.dragged

    readonly property color _containerColor: colors.resolveContainer(enabled, selected)
    readonly property color _labelColor: colors.resolveLabel(enabled, selected)
    readonly property color _leadingColor: colors.resolveLeading(enabled, selected)
    readonly property color _trailingColor: colors.resolveTrailing(enabled, selected)
    readonly property real _targetElevation: elevation
        ? elevation.resolve(enabled, _hovered, _focused, _pressed, _dragged) : 0
    readonly property var _targetShape: shapes ? shapes.resolve(selected, _pressed) : _spec.radius

    implicitWidth: Math.max(_spec.minimumTarget, Math.ceil(_startPad
        + (_hasLeading ? _leadingSize + _startGap : 0)
        + labelSlot.implicitWidth
        + (_hasTrailing ? _endGap + trailingSlot.implicitWidth : 0)
        + _endPad))
    readonly property real _contentHeight: Math.max(_spec.height, labelSlot.implicitHeight + contentPadding.top + contentPadding.bottom)
    implicitHeight: Math.max(_contentHeight, _spec.minimumTarget)
    Layout.minimumWidth: _spec.minimumTarget
    Layout.minimumHeight: implicitHeight
    topInset: Math.max(0, (height - _contentHeight) / 2)
    bottomInset: topInset

    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    font.family: Typography.labelLarge.family
    font.pixelSize: Typography.labelLarge.pixelSize
    font.weight: Typography.labelLarge.weight
    font.letterSpacing: Typography.labelLarge.letterSpacing

    Accessible.role: Accessible.CheckBox
    Accessible.checkable: true
    Accessible.checked: selected
    Accessible.name: text || (labelSlot.item instanceof Text ? labelSlot.item.text : "")

    HoverHandler { enabled: root.enabled; cursorShape: Qt.PointingHandCursor }
    PointHandler {
        enabled: root.enabled
        onActiveChanged: if (active) root.focusReason = Qt.MouseFocusReason
    }

    onClicked: {
        if (typeof root.onClick === "function")
            root.onClick();
    }
    Keys.forwardTo: [surface]

    Binding { target: root.interactionSource; when: !!target; property: "hovered"; value: root._hovered }
    Binding { target: root.interactionSource; when: !!target; property: "focused"; value: root._focused }
    Binding { target: root.interactionSource; when: !!target; property: "pressed"; value: root._pressed }

    function _styleItem(item, colorFn, iconSz) {
        if (!item) return;
        if (!(item instanceof T.Control)) item.Accessible.ignored = true;
        if (item instanceof MaterialSymbol) {
            if (Qt.colorEqual(item.color, "#000000"))
                item.color = Qt.binding(colorFn);
            if (iconSz > 0 && item.iconSize === 22)
                item.iconSize = iconSz;
        } else if (item instanceof Text) {
            if (Qt.colorEqual(item.color, "#000000"))
                item.color = Qt.binding(colorFn);
            if (item.font.family !== Fonts.ui)
                item.font = Qt.binding(() => root.font);
            item.elide = Text.ElideRight;
        }
    }

    background: ButtonSurface {
        id: surface
        objectName: "chipSurface"
        control: root
        tokens: Appearance.chip
        color: root._containerColor
        stateLayerColor: root._labelColor
        rippleColor: root._labelColor
        targetShape: root._targetShape
        shapeMotion: Appearance.animation.expressiveFastSpatial
        border.width: root.border ? (root.border.width ?? 0) : 0
        border.color: root.border ? (root.border.color ?? "transparent") : "transparent"

        SurfaceShadow {
            objectName: "chipShadow"
            targetElevation: root._targetElevation
            topLeftCorner: surface.topLeftRadius
            topRightCorner: surface.topRightRadius
            bottomRightCorner: surface.bottomRightRadius
            bottomLeftCorner: surface.bottomLeftRadius
            snapWhenDisabled: !root.enabled
            tint: Theme.colors.shadow
        }
    }

    contentItem: Item {
        LayoutMirroring.enabled: root.mirrored
        LayoutMirroring.childrenInherit: true

        Row {
            x: root.mirrored ? root._endPad : root._startPad
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: (root.contentPadding.top - root.contentPadding.bottom) / 2
            height: root._contentHeight
            spacing: root._hasLeading ? root._startGap : root._endGap

            Loader {
                id: avatarSlot
                objectName: "chipAvatar"
                active: root._hasAvatar
                visible: active
                width: root._spec.avatarSize
                height: root._spec.avatarSize
                anchors.verticalCenter: parent.verticalCenter
                sourceComponent: root._avatar
                opacity: root.enabled ? 1 : root._spec.disabledContentOpacity
                readonly property color contentColor: root._leadingColor
                readonly property real avatarSize: root._spec.avatarSize
                onLoaded: root._styleItem(item, () => root._leadingColor, root._spec.avatarSize)
            }

            Loader {
                id: leadingSlot
                objectName: "chipLeading"
                active: !root._hasAvatar && root.leadingIcon !== null
                visible: active
                anchors.verticalCenter: parent.verticalCenter
                sourceComponent: root.leadingIcon
                readonly property color contentColor: root._leadingColor
                readonly property real iconSize: root._spec.iconSize
                onLoaded: root._styleItem(item, () => root._leadingColor, root._spec.iconSize)
            }

            Loader {
                id: labelSlot
                objectName: "chipLabel"
                anchors.verticalCenter: parent.verticalCenter
                sourceComponent: root.label
                readonly property color contentColor: root._labelColor
                onLoaded: root._styleItem(item, () => root._labelColor, 0)
            }

            Loader {
                id: trailingSlot
                objectName: "chipTrailing"
                active: root.trailingIcon !== null
                visible: active
                anchors.verticalCenter: parent.verticalCenter
                sourceComponent: root.trailingIcon
                readonly property color contentColor: root._trailingColor
                readonly property real iconSize: root._spec.iconSize
                onLoaded: root._styleItem(item, () => root._trailingColor, root._spec.iconSize)
            }
        }
    }
}
