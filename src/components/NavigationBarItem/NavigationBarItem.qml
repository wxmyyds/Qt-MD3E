import QtQuick
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme
import MD3E.Icons

T.AbstractButton {
    id: root

    required property string iconName
    property var badge: null
    property string accessibleText: ""

    property string itemOrientation: _bar ? _bar.itemOrientation : "vertical"
    property color indicatorColor: _bar ? _bar.activeIndicatorColor : spec.activeIndicatorColor
    property color activeIconColor: _bar ? _bar.activeIconColor : spec.activeIconColor
    property color activeLabelColor: _bar ? _bar.activeLabelColor : spec.activeLabelColor
    property color inactiveIconColor: _bar ? _bar.inactiveIconColor : spec.inactiveIconColor
    property color inactiveLabelColor: _bar ? _bar.inactiveLabelColor : spec.inactiveLabelColor
    property color stateLayerColor: _bar ? _bar.stateLayerColor : spec.stateLayerColor
    property color focusIndicatorColor: _bar ? _bar.focusIndicatorColor : spec.focusIndicatorColor
    property real textScale: _bar ? _bar.textScale : 1.0

    property var _hostBar: null

    readonly property QtObject spec: Appearance.navigationBar
    readonly property var _bar: _hostBar ? _hostBar : (parent && parent.isNavigationBar ? parent : null)
    readonly property bool isHorizontal: itemOrientation === "horizontal"
    readonly property bool validBadge: badge === null || badge === undefined || typeof badge === "boolean"
        || (typeof badge === "number" && Number.isInteger(badge) && badge >= 0)
        || (typeof badge === "string" && badge.trim().length > 0
            && !/[\r\n\u2028\u2029]/.test(badge) && Array.from(badge).length <= 4)
    readonly property bool hasBadge: validBadge && badge !== null && badge !== undefined
        && badge !== false && badge !== 0
    readonly property bool valid: (itemOrientation === "vertical" || isHorizontal)
        && typeof text === "string" && text.trim().length > 0 && !/[\r\n\u2028\u2029]/.test(text)
        && typeof iconName === "string" && iconName.trim().length > 0 && !/[\r\n\u2028\u2029]/.test(iconName)
        && validBadge && Number.isFinite(textScale) && textScale > 0
    readonly property bool selected: checked
    readonly property bool rtl: LayoutMirroring.enabled
        || (_bar ? _bar.mirrored : Qt.application.layoutDirection === Qt.RightToLeft)
    readonly property bool interactive: valid && enabled && (!_bar || (_bar.valid && _bar.enabled))
    readonly property string badgeSummary: !badgeIndicator.active ? ""
        : badge === true ? qsTr("New notification") : badgeIndicator.displayText

    property real _selectionProgress: selected ? 1 : 0
    Behavior on _selectionProgress {
        enabled: root._ready
        NumberAnimation {
            duration: root.spec.indicatorMotion.duration
            easing.type: root.spec.indicatorMotion.type
            easing.bezierCurve: root.spec.indicatorMotion.bezierCurve
        }
    }
    readonly property real clampedProgress: Math.max(0, Math.min(1, _selectionProgress))
    property bool _ready: false

    readonly property color resolvedIconColor: !enabled
        ? ColorScheme.applyAlpha(inactiveIconColor, spec.disabledOpacity)
        : (selected ? activeIconColor : inactiveIconColor)
    readonly property color resolvedLabelColor: !enabled
        ? ColorScheme.applyAlpha(inactiveLabelColor, spec.disabledOpacity)
        : (selected ? activeLabelColor : inactiveLabelColor)

    readonly property real fullPillWidth: isHorizontal
        ? Math.ceil(spec.horizontalLeadingSpace + spec.iconSize + spec.horizontalIconLabelSpace
            + labelText.implicitWidth + spec.horizontalTrailingSpace)
        : spec.verticalIndicatorWidth
    readonly property real fullPillHeight: isHorizontal
        ? Math.max(spec.horizontalIndicatorHeight, Math.ceil(Math.max(spec.iconSize, labelText.implicitHeight) + 16))
        : spec.verticalIndicatorHeight

    TextMetrics {
        id: labelMetrics
        font: labelText.font
        text: root.text
    }

    readonly property real unelidedLabelWidth: Math.ceil(labelMetrics.advanceWidth)
    readonly property real naturalWidth: isHorizontal
        ? Math.max(spec.minimumTarget, Math.ceil(spec.horizontalLeadingSpace + spec.iconSize + spec.horizontalIconLabelSpace
            + unelidedLabelWidth + spec.horizontalTrailingSpace))
        : Math.max(spec.minimumTarget,
            Math.max(spec.verticalIndicatorWidth, unelidedLabelWidth) + 2 * spec.verticalHorizontalPadding)
    readonly property real naturalHeight: isHorizontal
        ? Math.max(spec.containerHeight, fullPillHeight + 2 * spec.verticalVerticalPadding)
        : Math.max(spec.containerHeight,
            Math.ceil(2 * spec.verticalVerticalPadding + fullPillHeight + spec.verticalIconLabelSpace + Math.max(labelMetrics.height, labelText.implicitHeight)))

    checkable: !_bar
    hoverEnabled: interactive
    focusPolicy: interactive ? Qt.TabFocus : Qt.NoFocus
    activeFocusOnTab: interactive
    visible: valid && (!_bar || _bar.valid)
    implicitWidth: valid ? naturalWidth : 0
    implicitHeight: valid ? naturalHeight : 0

    Accessible.role: Accessible.PageTab
    Accessible.name: {
        const base = accessibleText.trim().length > 0 ? accessibleText.trim() : text;
        return badgeSummary.length > 0 ? base + ", " + badgeSummary : base;
    }
    Accessible.checkable: true
    Accessible.checked: selected
    Accessible.focusable: interactive

    Component.onCompleted: {
        _selectionProgress = selected ? 1 : 0;
        _ready = true;
    }

    onVisibleChanged: {
        if (!visible) {
            down = false;
            if (focus) focus = false;
        }
    }
    onEnabledChanged: {
        if (!enabled) {
            down = false;
            if (focus) focus = false;
        }
    }

    PointHandler {
        id: pointerGuard
        enabled: root.interactive
        target: null
        acceptedButtons: Qt.LeftButton
        onActiveChanged: {
            if (active) {
                root.forceActiveFocus(Qt.MouseFocusReason);
                root.focusReason = Qt.MouseFocusReason;
            }
        }
    }

    onDownChanged: {
        if (!interactive) {
            ripple.finish();
            return;
        }
        if (down) {
            const lx = Math.max(0, Math.min(pressX - interactionBounds.x, interactionBounds.width));
            const ly = Math.max(0, Math.min(pressY - interactionBounds.y, interactionBounds.height));
            ripple.startAt(lx, ly);
        } else {
            ripple.finish();
        }
    }

    // Checkable AbstractButton automatically toggles checked on click; keep active destination
    // selected when re-clicked inside a NavigationBar and let the bar emit reselected(index).
    onCheckedChanged: {
        if (_ready && _bar && !_bar._syncingSelection) {
            if (checked && interactive) {
                _bar._syncCheckedFromChild(root);
            } else if (!checked && _bar.navItems.indexOf(root) === _bar.currentIndex) {
                checked = true;
            }
        }
    }

    onClicked: {
        if (!interactive) return;
        if (_bar) {
            _bar._activateItem(root);
        } else {
            checked = true;
        }
    }

    Keys.onPressed: event => {
        if (!interactive) return;
        if (_bar && [Qt.Key_Left, Qt.Key_Right, Qt.Key_Up, Qt.Key_Down, Qt.Key_Home, Qt.Key_End].includes(event.key)) {
            event.accepted = true;
            _bar.navigateFrom(root, event.key);
            return;
        }
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            event.accepted = true;
            if (!event.isAutoRepeat) root.click();
        }
    }
    Keys.onReleased: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            event.accepted = true;
        }
    }

    background: Item {
        readonly property real verticalContentHeight: root.fullPillHeight + root.spec.verticalIconLabelSpace + labelText.height
        readonly property real verticalTopOffset: Math.max(root.spec.verticalVerticalPadding, Math.round((root.height - verticalContentHeight) / 2))

        Item {
            id: interactionBounds
            objectName: "navItemIndicatorBounds"
            width: root.isHorizontal
                ? Math.min(Math.max(0, root.width - 4), root.fullPillWidth)
                : root.fullPillWidth
            height: root.fullPillHeight
            x: Math.round((root.width - width) / 2)
            y: root.isHorizontal
                ? Math.round((root.height - height) / 2)
                : parent.verticalTopOffset

            Rectangle {
                id: activePill
                objectName: "navItemActiveIndicator"
                anchors.centerIn: parent
                width: Math.max(0, parent.width * Math.max(0, root._selectionProgress))
                height: parent.height
                radius: height / 2
                color: root.indicatorColor
                opacity: root.enabled ? root.clampedProgress : root.clampedProgress * root.spec.disabledOpacity
                visible: opacity > 0.001 && width > 0.5
            }

            StateLayer {
                objectName: "navItemStateLayer"
                anchors.fill: parent
                layerRadius: height / 2
                enabled: root.interactive
                visible: !ripple.active && root.interactive
                hovered: root.hovered
                pressed: root.down
                focused: root.visualFocus
                color: root.stateLayerColor
            }

            RippleEffect {
                id: ripple
                objectName: "navItemRipple"
                anchors.fill: parent
                enabled: root.interactive
                color: root.stateLayerColor
                shapeRadius: height / 2
            }

            Rectangle {
                objectName: "navItemFocusRing"
                visible: root.interactive && root.visualFocus
                anchors.fill: parent
                anchors.margins: -(root.spec.focusOffset + root.spec.focusThickness)
                radius: height / 2
                color: "transparent"
                border.width: root.spec.focusThickness
                border.color: root.focusIndicatorColor
            }
        }
    }

    contentItem: Item {
        readonly property real verticalContentHeight: root.fullPillHeight + root.spec.verticalIconLabelSpace + labelText.height
        readonly property real verticalTopOffset: Math.max(root.spec.verticalVerticalPadding, Math.round((root.height - verticalContentHeight) / 2))
        readonly property real horizontalBlockWidth: root.spec.iconSize + root.spec.horizontalIconLabelSpace + labelText.width
        readonly property real horizontalStartX: Math.round((root.width - horizontalBlockWidth) / 2)

        Item {
            id: iconHost
            objectName: "navItemIconHost"
            width: root.spec.iconSize
            height: root.spec.iconSize
            x: !root.isHorizontal
                ? Math.round((root.width - width) / 2)
                : (root.rtl
                    ? parent.horizontalStartX + labelText.width + root.spec.horizontalIconLabelSpace
                    : parent.horizontalStartX)
            y: !root.isHorizontal
                ? Math.round(parent.verticalTopOffset + (root.fullPillHeight - height) / 2)
                : Math.round((root.height - height) / 2)

            MaterialSymbol {
                id: iconGlyph
                objectName: "navItemIcon"
                anchors.centerIn: parent
                iconSize: root.spec.iconSize
                text: root.iconName
                fill: root.selected ? 1 : 0
                color: root.resolvedIconColor
                Accessible.ignored: true
                Behavior on color {
                    enabled: root._ready
                    ColorAnimation {
                        duration: root.spec.effectsMotion.duration
                        easing.type: root.spec.effectsMotion.type
                        easing.bezierCurve: root.spec.effectsMotion.bezierCurve
                    }
                }
            }

            Badge {
                id: badgeIndicator
                objectName: "navItemBadge"
                target: iconHost
                mirrored: root.rtl
                value: root.badge === true ? undefined : (root.hasBadge ? root.badge : 0)
                shown: root.hasBadge
            }
        }

        Text {
            id: labelText
            objectName: "navItemLabel"
            readonly property real maxAvailableWidth: !root.isHorizontal
                ? Math.max(24, root.width - 2 * root.spec.verticalHorizontalPadding)
                : Math.max(24, root.width - root.spec.horizontalLeadingSpace - root.spec.horizontalTrailingSpace
                    - root.spec.iconSize - root.spec.horizontalIconLabelSpace)
            width: Math.min(implicitWidth, maxAvailableWidth)
            x: !root.isHorizontal
                ? Math.round((root.width - width) / 2)
                : (root.rtl
                    ? parent.horizontalStartX
                    : parent.horizontalStartX + root.spec.iconSize + root.spec.horizontalIconLabelSpace)
            y: !root.isHorizontal
                ? Math.round(parent.verticalTopOffset + root.fullPillHeight + root.spec.verticalIconLabelSpace)
                : Math.round((root.height - height) / 2)
            text: root.text
            textFormat: Text.PlainText
            horizontalAlignment: !root.isHorizontal ? Text.AlignHCenter : (root.rtl ? Text.AlignRight : Text.AlignLeft)
            verticalAlignment: Text.AlignVCenter
            wrapMode: root.textScale > 1.01 ? Text.Wrap : Text.NoWrap
            maximumLineCount: root.textScale > 1.01 ? 2 : 1
            elide: Text.ElideRight
            font.family: root.spec.typography.family
            font.pixelSize: Math.max(1, Math.round(root.spec.typography.pixelSize * root.textScale))
            font.weight: root.selected ? Font.Bold : root.spec.typography.weight
            font.letterSpacing: root.spec.typography.letterSpacing
            color: root.resolvedLabelColor
            Accessible.ignored: true
            Behavior on color {
                enabled: root._ready
                ColorAnimation {
                    duration: root.spec.effectsMotion.duration
                    easing.type: root.spec.effectsMotion.type
                    easing.bezierCurve: root.spec.effectsMotion.bezierCurve
                }
            }
        }
    }
}
