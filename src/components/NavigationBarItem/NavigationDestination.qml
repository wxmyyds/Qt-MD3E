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

    property QtObject spec
    property var _bar
    property bool available: true
    property real indicatorInset: 0
    property bool fillIndicator: false
    property bool trailingBadge: false
    property bool wrapLabels: false
    property QtObject labelStyle: spec.typography
    property real labelHeight: spec.labelLineHeight
    property real layoutProgress: isHorizontal ? 1 : 0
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
    readonly property bool interactive: valid && available && enabled && (!_bar || (_bar.valid && _bar.enabled))
    readonly property string badgeSummary: !badgeIndicator.active ? ""
        : badge === true ? qsTr("New notification") : badgeIndicator.displayText

    property bool _ready: false
    readonly property bool animateSelection: _ready && visible && (!_bar || _bar._ready)
    // Keep the bindings live. Only the spatial channel may overshoot.
    property real _selectionProgress: selected ? 1 : 0
    Behavior on _selectionProgress {
        enabled: root.animateSelection
        NumberAnimation {
            duration: root.spec.indicatorMotion.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.spec.indicatorMotion.curve
        }
    }
    property real _selectionEffect: selected ? 1 : 0
    Behavior on _selectionEffect {
        enabled: root.animateSelection
        NumberAnimation {
            duration: root.spec.effectsMotion.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.spec.effectsMotion.curve
        }
    }

    readonly property color resolvedIconColor: !enabled
        ? ColorScheme.applyAlpha(inactiveIconColor, spec.disabledOpacity)
        : (selected ? activeIconColor : inactiveIconColor)
    readonly property color resolvedLabelColor: !enabled
        ? ColorScheme.applyAlpha(inactiveLabelColor, spec.disabledOpacity)
        : (selected ? activeLabelColor : inactiveLabelColor)

    // A wide badge extends beyond the icon into the label's leading edge.
    readonly property real badgeSpace: trailingBadge && hasBadge ? badgeIndicator.width + spec.horizontalIconLabelSpace : 0
    readonly property real iconLabelGap: trailingBadge ? spec.horizontalIconLabelSpace : Math.max(spec.horizontalIconLabelSpace,
        hasBadge ? badgeIndicator.width - Appearance.badge.trailingInset : 0)
    readonly property real horizontalInsets: spec.horizontalLeadingSpace + spec.iconSize
        + iconLabelGap + spec.horizontalTrailingSpace + badgeSpace
    readonly property real expandedPillWidth: fillIndicator ? width - 2 * indicatorInset : horizontalInsets + labelText.width
    readonly property real fullPillWidth: spec.verticalIndicatorWidth + (expandedPillWidth - spec.verticalIndicatorWidth) * layoutProgress
    readonly property real fullPillHeight: spec.verticalIndicatorHeight + layoutProgress
        * (spec.horizontalIndicatorHeight + Math.max(0, labelText.height - spec.iconSize) - spec.verticalIndicatorHeight)

    // Measure the bold layout, including glyph overhang, without changing slots on selection.
    Text {
        id: labelMetrics
        visible: false
        Accessible.ignored: true
        textFormat: Text.PlainText
        font.family: labelText.font.family
        font.pixelSize: labelText.font.pixelSize
        font.letterSpacing: labelText.font.letterSpacing
        font.weight: Font.Bold
        text: root.text
    }

    readonly property real unelidedLabelWidth: Math.ceil(labelMetrics.implicitWidth)
    readonly property real naturalWidth: Math.max(spec.minimumTarget, isHorizontal
        ? horizontalInsets + unelidedLabelWidth
        : Math.max(spec.verticalIndicatorWidth, unelidedLabelWidth) + 2 * spec.verticalHorizontalPadding)
    readonly property real verticalContentHeight: fullPillHeight + spec.verticalIconLabelSpace + labelText.height
    readonly property real naturalHeight: Math.max(spec.containerHeight, isHorizontal
        ? fullPillHeight + 2 * spec.horizontalVerticalPadding
        : verticalContentHeight + 2 * spec.verticalVerticalPadding)

    checkable: !_bar
    hoverEnabled: interactive
    focusPolicy: interactive ? Qt.TabFocus : Qt.NoFocus
    activeFocusOnTab: interactive
    visible: valid && available && (!_bar || _bar.valid)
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

    Component.onCompleted: _ready = true
    onVisibleChanged: if (!visible && focus) focus = false
    onEnabledChanged: if (!enabled && focus) focus = false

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

    onCheckedChanged: {
        if (!_ready || !_bar || !_bar._ready || _bar._syncingSelection) return;
        const index = _bar.navItems.indexOf(root);
        if (index < 0) return;
        if (checked && interactive) _bar.currentIndex = index;
        else checked = index === _bar.currentIndex;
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
        Item {
            id: interactionBounds
            objectName: "navItemIndicatorBounds"
            width: Math.min(root.width, root.fullPillWidth)
            height: root.fullPillHeight
            readonly property real centeredX: (root.width - width) / 2
            readonly property real edgeX: root.rtl ? root.width - width - root.indicatorInset : root.indicatorInset
            x: Math.round(root.indicatorInset > 0 ? centeredX + (edgeX - centeredX) * root.layoutProgress : centeredX)
            y: Math.round((root.height - height - (1 - root.layoutProgress) * (root.spec.verticalIconLabelSpace + labelText.height)) / 2)

            Rectangle {
                id: activePill
                objectName: "navItemActiveIndicator"
                // Expand both edges from the icon, including in horizontal RTL layouts.
                readonly property real originX: iconHost.x + iconHost.width / 2 - interactionBounds.x
                x: originX * (1 - Math.max(0, root._selectionProgress))
                width: parent.width * Math.max(0, root._selectionProgress)
                height: parent.height
                radius: height / 2
                color: root.indicatorColor
                opacity: root._selectionEffect * (root.enabled ? 1 : root.spec.disabledOpacity)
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
        Item {
            id: iconHost
            objectName: "navItemIconHost"
            width: root.spec.iconSize
            height: root.spec.iconSize
            readonly property real start: root.rtl ? interactionBounds.width - root.spec.horizontalLeadingSpace - width
                : root.spec.horizontalLeadingSpace
            x: interactionBounds.x + Math.round((1 - root.layoutProgress) * (interactionBounds.width - width) / 2
                + root.layoutProgress * start)
            y: interactionBounds.y + Math.round((interactionBounds.height - height) / 2)

            MaterialSymbol {
                id: iconGlyph
                objectName: "navItemIcon"
                anchors.centerIn: parent
                iconSize: root.spec.iconSize
                text: root.iconName
                fill: root._selectionEffect
                color: root.resolvedIconColor
                Accessible.ignored: true
                Behavior on color {
                    enabled: root.animateSelection
                    ColorAnimation {
                        duration: root.spec.effectsMotion.duration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: root.spec.effectsMotion.curve
                    }
                }
            }
        }

        Badge {
            id: badgeIndicator
            objectName: "navItemBadge"
            target: root.trailingBadge ? null : iconHost
            mirrored: root.rtl
            value: root.badge === true ? undefined : (root.hasBadge ? root.badge : 0)
            shown: root.hasBadge
            x: root.rtl ? labelText.x - root.spec.horizontalIconLabelSpace - width
                : labelText.x + labelText.width + root.spec.horizontalIconLabelSpace
            y: (root.height - height) / 2
        }

        Text {
            id: labelText
            objectName: "navItemLabel"
            readonly property real maxAvailableWidth: Math.max(0, root.width - (root.isHorizontal
                ? root.horizontalInsets + 2 * root.indicatorInset : 2 * root.spec.verticalHorizontalPadding))
            width: Math.min(root.unelidedLabelWidth, maxAvailableWidth)
            x: !root.isHorizontal ? Math.round((root.width - width) / 2)
                : root.rtl ? iconHost.x - root.iconLabelGap - width
                : iconHost.x + iconHost.width + root.iconLabelGap
            y: !root.isHorizontal ? interactionBounds.y + interactionBounds.height + root.spec.verticalIconLabelSpace
                : Math.round((root.height - height) / 2)
            opacity: Math.abs(2 * root.layoutProgress - 1)
            text: root.text
            textFormat: Text.PlainText
            horizontalAlignment: !root.isHorizontal ? Text.AlignHCenter : (root.rtl ? Text.AlignRight : Text.AlignLeft)
            verticalAlignment: Text.AlignVCenter
            wrapMode: root.wrapLabels || root.textScale > 1 ? Text.Wrap : Text.NoWrap
            lineHeightMode: Text.FixedHeight
            lineHeight: Math.ceil(root.labelHeight * root.textScale)
            elide: (root.wrapLabels || root.textScale > 1) && root.textScale <= 2 ? Text.ElideNone : Text.ElideRight
            font.family: root.labelStyle.family
            font.pixelSize: Math.max(1, Math.round(root.labelStyle.pixelSize * root.textScale))
            font.weight: root.selected ? Font.Bold : root.labelStyle.weight
            font.letterSpacing: root.spec.labelTracking
            color: root.resolvedLabelColor
            Accessible.ignored: true
            Behavior on color {
                enabled: root.animateSelection
                ColorAnimation {
                    duration: root.spec.effectsMotion.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: root.spec.effectsMotion.curve
                }
            }
        }
    }
}
