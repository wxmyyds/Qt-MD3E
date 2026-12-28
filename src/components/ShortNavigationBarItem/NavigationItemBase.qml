pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import MD3E.Icons
import MD3E.Theme

FocusScope {
    id: root

    required property bool selected
    required property var onClick
    required property Component icon
    property Component label: null
    property int iconPosition: NavigationItemIconPosition.Top
    property NavigationItemColors colors: ShortNavigationBarItemDefaults.colors()
    property QtObject interactionSource: null

    property bool _isWideRail: false
    property bool _railExpanded: false
    property var _indicatorPadding: null

    readonly property alias hovered: input.hovered
    readonly property alias down: input.down
    readonly property alias visualFocus: input.visualFocus

    readonly property bool _startLayout: iconPosition === NavigationItemIconPosition.Start
    readonly property bool _hasLabel: label !== null
    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property QtObject _labelStyle: (_isWideRail && _railExpanded && _startLayout) ? Typography.labelLarge : Typography.labelMedium
    readonly property real _iconSize: 24
    readonly property color _iconColor: colors.resolveIcon(enabled, selected)
    readonly property color _textColor: colors.resolveText(enabled, selected, _startLayout)

    // Pill metrics
    readonly property real _topIndicatorW: 56
    readonly property real _topIndicatorH: 32
    readonly property real _startPadH: _indicatorPadding?.horizontal ?? 16
    readonly property real _startPadV: _indicatorPadding?.vertical ?? (_isWideRail ? 16 : 8)
    readonly property real _startGap: _isWideRail ? 12 : 4
    readonly property real _topGap: 4

    readonly property real _startContentW: _iconSize + (_hasLabel ? _startGap + labelSlot.implicitWidth : 0)
    readonly property real _startIndicatorW: _startContentW + 2 * _startPadH
    readonly property real _startIndicatorH: _isWideRail ? Math.max(56, _iconSize + 2 * _startPadV) : 40

    readonly property real _pillTargetW: _startLayout ? _startIndicatorW : _topIndicatorW
    readonly property real _pillTargetH: _startLayout ? _startIndicatorH : _topIndicatorH

    property bool _ready: false
    Component.onCompleted: _ready = true

    property real _animProgress: selected ? 1 : 0
    Behavior on _animProgress {
        enabled: root._ready && root.visible && root.enabled
        NumberAnimation {
            duration: Appearance.fastSpatial.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Appearance.fastSpatial.curve
        }
    }

    implicitWidth: {
        if (_isWideRail) {
            if (_railExpanded && _startLayout) return Math.max(220, 20 + _startIndicatorW + 20);
            return 96;
        }
        if (_startLayout) return _startIndicatorW + 16;
        return Math.max(_topIndicatorW, labelSlot.implicitWidth) + 16;
    }
    implicitHeight: {
        if (_isWideRail) return _railExpanded && _startLayout ? Math.max(56, _startIndicatorH) : 64;
        return 64;
    }

    Accessible.ignored: true
    LayoutMirroring.childrenInherit: true

    function _styleSlot(item, colorFn, isText) {
        if (!item) return;
        if (!(item instanceof T.Control)) item.Accessible.ignored = true;
        if (item instanceof MaterialSymbol) {
            if (Qt.colorEqual(item.color, "#000000"))
                item.color = Qt.binding(colorFn);
            if (item.iconSize === 22)
                item.iconSize = root._iconSize;
        } else if (isText && item instanceof Text) {
            if (Qt.colorEqual(item.color, "#000000"))
                item.color = Qt.binding(colorFn);
            item.font.family = Qt.binding(() => root._labelStyle.family);
            item.font.pixelSize = Qt.binding(() => root._labelStyle.pixelSize);
            item.font.weight = Qt.binding(() => root._labelStyle.weight);
            item.font.letterSpacing = Qt.binding(() => root._labelStyle.letterSpacing);
            item.elide = Text.ElideRight;
            item.maximumLineCount = 1;
        }
    }

    // Pill position within root
    readonly property real _pillX: {
        if (_isWideRail && _railExpanded && _startLayout) {
            return _rtl ? Math.max(0, width - 20 - _pillTargetW) : 20;
        }
        return (width - _pillTargetW) / 2;
    }
    readonly property real _pillY: {
        if (_startLayout) return (height - _pillTargetH) / 2;
        if (!_hasLabel) return (height - _pillTargetH) / 2;
        const totalH = _pillTargetH + _topGap + labelSlot.height;
        return (height - totalH) / 2;
    }

    T.AbstractButton {
        id: input
        objectName: "navItemInput"
        anchors.fill: parent
        focus: true
        focusPolicy: Qt.StrongFocus
        hoverEnabled: true
        Accessible.role: Accessible.PageTab
        Accessible.selected: root.selected
        Accessible.selectable: true
        Accessible.name: root.Accessible.name || (labelSlot.item instanceof Text ? labelSlot.item.text : "")
        HoverHandler { enabled: root.enabled; cursorShape: Qt.PointingHandCursor }
        PointHandler {
            enabled: root.enabled
            onActiveChanged: if (active) input.focusReason = Qt.MouseFocusReason
        }
        onClicked: if (typeof root.onClick === "function") root.onClick()
        onPressed: ripple.startAt(
            Math.max(0, Math.min(indicatorHost.width, pressX - indicatorHost.x)),
            Math.max(0, Math.min(indicatorHost.height, pressY - indicatorHost.y))
        )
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

    Binding { target: root.interactionSource; when: !!target; property: "hovered"; value: root.enabled && input.hovered }
    Binding { target: root.interactionSource; when: !!target; property: "focused"; value: root.enabled && input.visualFocus }
    Binding { target: root.interactionSource; when: !!target; property: "pressed"; value: root.enabled && input.down }

    Item {
        id: indicatorHost
        objectName: "navIndicatorHost"
        x: root._pillX
        y: root._pillY
        width: Math.min(root.width - (root._isWideRail && root._railExpanded && root._startLayout ? 40 : 0), root._pillTargetW)
        height: root._pillTargetH

        Rectangle {
            id: pillFill
            objectName: "navIndicator"
            anchors.centerIn: parent
            readonly property real progress: Math.max(0, Math.min(1, root._animProgress))
            width: parent.width * (0.4 + 0.6 * progress)
            height: parent.height
            radius: height / 2
            opacity: root.selected || progress > 0.01 ? Math.min(1, progress * 1.4) : 0
            color: root.colors.selectedIndicatorColor
            antialiasing: true
        }

        StateLayer {
            objectName: "navState"
            anchors.fill: parent
            layerRadius: height / 2
            hovered: root.enabled && input.hovered
            focused: root.enabled && input.visualFocus
            color: root.selected ? root.colors.selectedIconColor : Theme.colors.onSurface
        }

        RippleEffect {
            id: ripple
            objectName: "navRipple"
            anchors.fill: parent
            shapeRadius: height / 2
            enabled: root.enabled && root.visible
            color: root.colors.selectedIconColor
        }

        Rectangle {
            objectName: "navFocusRing"
            visible: root.enabled && input.visualFocus
            anchors.fill: parent
            anchors.margins: -5
            radius: height / 2
            color: "transparent"
            border.width: 3
            border.color: Theme.colors.secondary
            antialiasing: true
        }
    }

    Loader {
        id: iconSlot
        objectName: "navIcon"
        sourceComponent: root.icon
        readonly property color contentColor: root._iconColor
        x: {
            if (root._startLayout) {
                return root._rtl
                    ? indicatorHost.x + indicatorHost.width - root._startPadH - width
                    : indicatorHost.x + root._startPadH;
            }
            return indicatorHost.x + (indicatorHost.width - width) / 2;
        }
        y: indicatorHost.y + (indicatorHost.height - height) / 2
        onLoaded: root._styleSlot(item, () => root._iconColor, false)
    }

    Loader {
        id: labelSlot
        objectName: "navLabel"
        active: root._hasLabel
        visible: active
        sourceComponent: root.label
        readonly property color contentColor: root._textColor
        readonly property real maxLabelW: root._startLayout
            ? Math.max(0, indicatorHost.width - 2 * root._startPadH - root._iconSize - root._startGap)
            : Math.max(0, root.width - 8)
        width: Math.min(implicitWidth, maxLabelW)
        x: {
            if (root._startLayout) {
                return root._rtl
                    ? iconSlot.x - root._startGap - width
                    : iconSlot.x + iconSlot.width + root._startGap;
            }
            return (root.width - width) / 2;
        }
        y: root._startLayout
            ? indicatorHost.y + (indicatorHost.height - height) / 2
            : indicatorHost.y + indicatorHost.height + root._topGap
        onLoaded: root._styleSlot(item, () => root._textColor, true)
    }
}
