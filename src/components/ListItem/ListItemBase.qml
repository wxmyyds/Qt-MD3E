pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Icons
import MD3E.Theme

FocusScope {
    id: root

    property Component headlineContent: null
    property Component content: null
    readonly property Component _effHeadline: content ? content : headlineContent
    property Component leadingContent: null
    property Component trailingContent: null
    property Component overlineContent: null
    property Component supportingContent: null

    property var onClick: null
    property var onLongClick: null
    property string onLongClickLabel: ""
    property var selected: undefined
    property var checked: undefined
    property var onCheckedChange: null

    property var verticalAlignment: ListItemDefaults.verticalAlignment()
    property ListItemShapes shapes: ListItemDefaults.shapes()
    property ListItemColors colors: ListItemDefaults.colors()
    property ListItemElevation elevation: ListItemDefaults.elevation()
    property var contentPadding: ListItemDefaults.contentPadding
    property QtObject interactionSource: null

    readonly property bool _isToggle: typeof checked === "boolean" && typeof onCheckedChange === "function"
    readonly property bool _isSelect: typeof selected === "boolean" && typeof onClick === "function"
    readonly property bool _isAction: !_isSelect && !_isToggle && typeof onClick === "function"
    readonly property bool _interactive: _isToggle || _isSelect || _isAction
    readonly property bool _selectedState: _isToggle ? checked : (_isSelect ? selected : false)
    readonly property bool _hovered: enabled && visible && (_interactive ? input.hovered : !!interactionSource?.hovered)
    readonly property bool _focused: enabled && visible && (_interactive ? input.visualFocus : !!interactionSource?.focused)
    readonly property bool _pressed: enabled && visible && (_interactive ? input.down : !!interactionSource?.pressed)
    readonly property bool _dragged: enabled && visible && !!interactionSource?.dragged
    readonly property bool _rtl: LayoutMirroring.enabled

    readonly property real _padStart: contentPadding?.start ?? 16
    readonly property real _padEnd: contentPadding?.end ?? 16
    readonly property real _padTop: contentPadding?.top ?? 10
    readonly property real _padBottom: contentPadding?.bottom ?? 10
    readonly property real _gap: Appearance.list.gap

    readonly property int _lineTier: {
        const extra = (overlineContent ? 1 : 0) + (supportingContent ? 1 : 0);
        if (extra >= 2 || (supportingSlot.item && supportingSlot.item.implicitHeight > 28)) return 3;
        if (extra === 1) return 2;
        return 1;
    }
    readonly property real _minHeight: _lineTier === 3 ? Appearance.list.threeLineHeight
        : _lineTier === 2 ? Appearance.list.twoLineHeight : Appearance.list.oneLineHeight
    readonly property real _innerContentHeight: Math.max(
        leadingSlot.height,
        textColumn.implicitHeight,
        trailingSlot.height
    )
    readonly property bool _alignTop: verticalAlignment === Qt.AlignTop
        || (verticalAlignment === "auto" && (_innerContentHeight >= 60 || (_padTop + _innerContentHeight + _padBottom) >= 80))

    readonly property color _containerColor: colors.resolveContainer(enabled, _selectedState, _dragged)
    readonly property color _headlineColor: colors.resolveRole("content", enabled, _selectedState, _dragged)
    readonly property color _leadingColor: colors.resolveRole("leadingContent", enabled, _selectedState, _dragged)
    readonly property color _trailingColor: colors.resolveRole("trailingContent", enabled, _selectedState, _dragged)
    readonly property color _overlineColor: colors.resolveRole("overlineContent", enabled, _selectedState, _dragged)
    readonly property color _supportingColor: colors.resolveRole("supportingContent", enabled, _selectedState, _dragged)
    readonly property var _targetShape: shapes.resolve(
        _interactive || interactionSource !== null,
        enabled, _selectedState, _hovered, _focused, _pressed, _dragged
    )
    readonly property real _targetElevation: !enabled ? 0 : (_dragged ? elevation.draggedElevation : elevation.elevation)

    property bool _ready: false
    Component.onCompleted: _ready = true

    function _resolveCorner(spec, key, fallbackKey) {
        const limit = Math.min(width, height) / 2;
        if (typeof spec === "number")
            return Math.max(0, Math.min(spec >= 9000 ? limit : spec, limit));
        if (spec && typeof spec === "object") {
            let v = spec[key];
            if (v === undefined && fallbackKey) v = spec[fallbackKey];
            if (v === undefined) v = spec.radius ?? 0;
            return Math.max(0, Math.min(v >= 9000 ? limit : v, limit));
        }
        return 0;
    }

    property real _tl: _resolveCorner(_targetShape, _rtl ? "topEnd" : "topStart", "topLeft")
    property real _tr: _resolveCorner(_targetShape, _rtl ? "topStart" : "topEnd", "topRight")
    property real _br: _resolveCorner(_targetShape, _rtl ? "bottomStart" : "bottomEnd", "bottomRight")
    property real _bl: _resolveCorner(_targetShape, _rtl ? "bottomEnd" : "bottomStart", "bottomLeft")

    component CornerSpring: NumberAnimation {
        duration: Appearance.fastSpatial.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Appearance.fastSpatial.curve
    }
    Behavior on _tl { enabled: root._ready; CornerSpring {} }
    Behavior on _tr { enabled: root._ready; CornerSpring {} }
    Behavior on _br { enabled: root._ready; CornerSpring {} }
    Behavior on _bl { enabled: root._ready; CornerSpring {} }

    readonly property real _naturalTextWidth: Math.max(
        overlineSlot.implicitWidth,
        headlineSlot.implicitWidth,
        supportingSlot.implicitWidth
    )
    implicitWidth: Math.max(240, _padStart + (leadingContent ? leadingSlot.implicitWidth + _gap : 0)
        + Math.min(200, _naturalTextWidth) + (trailingContent ? _gap + trailingSlot.implicitWidth : 0) + _padEnd)
    implicitHeight: Math.max(_minHeight, _padTop + _innerContentHeight + _padBottom)
    Layout.fillWidth: true
    Layout.minimumHeight: implicitHeight
    Accessible.ignored: _interactive
    Accessible.role: Accessible.ListItem
    LayoutMirroring.childrenInherit: true

    function _styleSlot(item, colorFn, styleObj, defaultIconSz = 0, multiline = false) {
        if (!item) return;
        if (!(item instanceof T.Control)) item.Accessible.ignored = true;
        if (item instanceof MaterialSymbol) {
            if (Qt.colorEqual(item.color, "#000000"))
                item.color = Qt.binding(colorFn);
            if (defaultIconSz > 0 && item.iconSize === 22)
                item.iconSize = defaultIconSz;
        } else if (item instanceof Text) {
            if (Qt.colorEqual(item.color, "#000000"))
                item.color = Qt.binding(colorFn);
            if (styleObj && item.font.family !== Fonts.ui) {
                item.font.family = Qt.binding(() => styleObj.family);
                item.font.pixelSize = Qt.binding(() => styleObj.pixelSize);
                item.font.weight = Qt.binding(() => styleObj.weight);
                item.font.letterSpacing = Qt.binding(() => styleObj.letterSpacing);
            }
            if (multiline) {
                item.wrapMode = Text.Wrap;
                item.width = Qt.binding(() => supportingSlot.width);
            } else {
                item.elide = Text.ElideRight;
                item.width = Qt.binding(() => item.parent ? item.parent.width : 0);
            }
        }
    }

    Rectangle {
        id: surface
        objectName: "listItemSurface"
        anchors.fill: parent
        color: root._containerColor
        // Qt 6.8 software occlusion checks radius, not the individual corners.
        radius: Math.max(topLeftRadius, topRightRadius, bottomLeftRadius, bottomRightRadius)
        topLeftRadius: Math.max(0, Math.min(root._tl, width / 2, height / 2))
        topRightRadius: Math.max(0, Math.min(root._tr, width / 2, height / 2))
        bottomRightRadius: Math.max(0, Math.min(root._br, width / 2, height / 2))
        bottomLeftRadius: Math.max(0, Math.min(root._bl, width / 2, height / 2))

        Behavior on color {
            enabled: root._ready
            ColorAnimation {
                duration: Appearance.animation.expressiveEffects.duration
                easing.type: Appearance.animation.expressiveEffects.type
                easing.bezierCurve: Appearance.animation.expressiveEffects.bezierCurve
            }
        }

        SurfaceShadow {
            objectName: "listItemShadow"
            targetElevation: root._targetElevation
            topLeftCorner: surface.topLeftRadius
            topRightCorner: surface.topRightRadius
            bottomRightCorner: surface.bottomRightRadius
            bottomLeftCorner: surface.bottomLeftRadius
            snapWhenDisabled: !root.enabled
            tint: Theme.colors.shadow
        }

        StateLayer {
            objectName: "listItemState"
            anchors.fill: parent
            visible: root._interactive || root.interactionSource !== null
            enabled: root.enabled
            topLeftRadius: surface.topLeftRadius
            topRightRadius: surface.topRightRadius
            bottomRightRadius: surface.bottomRightRadius
            bottomLeftRadius: surface.bottomLeftRadius
            hovered: root._hovered
            focused: root._focused
            dragged: root._dragged
            color: root._headlineColor
        }

        RippleEffect {
            id: ripple
            objectName: "listItemRipple"
            anchors.fill: parent
            enabled: root._interactive && root.enabled && root.visible
            color: root._headlineColor
            topLeftRadius: surface.topLeftRadius
            topRightRadius: surface.topRightRadius
            bottomRightRadius: surface.bottomRightRadius
            bottomLeftRadius: surface.bottomLeftRadius
        }
    }

    T.AbstractButton {
        id: input
        objectName: "listItemInput"
        anchors.fill: parent
        visible: root._interactive
        enabled: root._interactive && root.enabled
        focus: root._interactive && root.enabled
        focusPolicy: root._interactive ? Qt.StrongFocus : Qt.NoFocus
        hoverEnabled: root._interactive
        Accessible.ignored: !root._interactive
        Accessible.role: root._isToggle ? Accessible.CheckBox
            : root._isSelect ? Accessible.RadioButton : Accessible.Button
        Accessible.checkable: root._isToggle || root._isSelect
        Accessible.checked: root._selectedState
        Accessible.name: root.Accessible.name || (headlineSlot.item instanceof Text ? headlineSlot.item.text : "")
        Accessible.description: root.Accessible.description || (supportingSlot.item instanceof Text ? supportingSlot.item.text : "")
        HoverHandler { enabled: root._interactive; cursorShape: Qt.PointingHandCursor }
        PointHandler {
            enabled: root._interactive
            onActiveChanged: if (active) input.focusReason = Qt.MouseFocusReason
        }
        onClicked: {
            if (root._isToggle) root.onCheckedChange(!root.checked);
            else if (typeof root.onClick === "function") root.onClick();
        }
        onPressAndHold: {
            if (typeof root.onLongClick === "function") root.onLongClick();
        }
        onPressed: ripple.startAt(pressX, pressY)
        onReleased: ripple.finish()
        onCanceled: ripple.clear()
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                input.focusReason = Qt.TabFocusReason;
            if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter) return;
            event.accepted = true;
            if (!event.isAutoRepeat) input.click();
        }
    }

    Binding { target: root.interactionSource; when: root._interactive; property: "hovered"; value: root._hovered }
    Binding { target: root.interactionSource; when: root._interactive; property: "focused"; value: root._focused }
    Binding { target: root.interactionSource; when: root._interactive; property: "pressed"; value: root._pressed }

    Item {
        id: bodyRow
        anchors.fill: parent
        anchors.leftMargin: root._rtl ? root._padEnd : root._padStart
        anchors.rightMargin: root._rtl ? root._padStart : root._padEnd
        anchors.topMargin: root._padTop
        anchors.bottomMargin: root._padBottom

        Loader {
            id: leadingSlot
            objectName: "listItemLeading"
            active: root.leadingContent !== null
            visible: active
            sourceComponent: root.leadingContent
            x: root._rtl ? parent.width - width : 0
            y: root._alignTop ? 0 : (parent.height - height) / 2
            readonly property color contentColor: root._leadingColor
            readonly property real iconSize: Appearance.list.iconSize
            onLoaded: root._styleSlot(item, () => root._leadingColor, null, Appearance.list.iconSize, false)
        }

        Column {
            id: textColumn
            readonly property real startOffset: leadingSlot.visible ? leadingSlot.width + root._gap : 0
            readonly property real endOffset: trailingSlot.visible ? trailingSlot.width + root._gap : 0
            x: root._rtl ? endOffset : startOffset
            width: Math.max(0, parent.width - startOffset - endOffset)
            y: root._alignTop ? 0 : (parent.height - height) / 2
            spacing: 2

            Loader {
                id: overlineSlot
                objectName: "listItemOverline"
                active: root.overlineContent !== null
                visible: active
                width: parent.width
                sourceComponent: root.overlineContent
                readonly property color contentColor: root._overlineColor
                onLoaded: root._styleSlot(item, () => root._overlineColor, Typography.labelSmall, 0, false)
            }

            Loader {
                id: headlineSlot
                objectName: "listItemHeadline"
                active: root._effHeadline !== null
                visible: active
                width: parent.width
                sourceComponent: root._effHeadline
                readonly property color contentColor: root._headlineColor
                onLoaded: root._styleSlot(item, () => root._headlineColor, Typography.bodyLarge, 0, false)
            }

            Loader {
                id: supportingSlot
                objectName: "listItemSupporting"
                active: root.supportingContent !== null
                visible: active
                width: parent.width
                sourceComponent: root.supportingContent
                readonly property color contentColor: root._supportingColor
                onLoaded: root._styleSlot(item, () => root._supportingColor, Typography.bodyMedium, 0, true)
            }
        }

        Loader {
            id: trailingSlot
            objectName: "listItemTrailing"
            active: root.trailingContent !== null
            visible: active
            sourceComponent: root.trailingContent
            x: root._rtl ? 0 : parent.width - width
            y: root._alignTop ? 0 : (parent.height - height) / 2
            readonly property color contentColor: root._trailingColor
            readonly property real iconSize: Appearance.list.iconSize
            onLoaded: root._styleSlot(item, () => root._trailingColor, Typography.labelSmall, Appearance.list.iconSize, false)
        }
    }

    Rectangle {
        objectName: "listItemFocusRing"
        visible: root._interactive && root.enabled && input.visualFocus
        anchors.fill: surface
        anchors.margins: 2
        color: "transparent"
        topLeftRadius: Math.max(0, surface.topLeftRadius - 2)
        topRightRadius: Math.max(0, surface.topRightRadius - 2)
        bottomRightRadius: Math.max(0, surface.bottomRightRadius - 2)
        bottomLeftRadius: Math.max(0, surface.bottomLeftRadius - 2)
        border.width: Appearance.list.focusThickness
        border.color: Theme.colors.secondary
        antialiasing: true
        Accessible.ignored: true
    }
}
