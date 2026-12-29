pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Icons
import MD3E.Theme

FocusScope {
    id: root

    required property Component text
    property Component leadingIcon: null
    property Component trailingContent: null
    property Component supportingText: null
    property var horizontalArrangement: MenuDefaults.dropdownMenuItemHorizontalArrangement
    property var contentPadding: _expressive ? MenuDefaults.dropdownMenuSelectableItemContentPadding
                                             : MenuDefaults.dropdownMenuItemContentPadding
    property QtObject interactionSource: null

    readonly property bool _isMenuItem: true
    readonly property alias _input: input
    property bool _expressive: true
    required property int _role
    required property var _shapeSpec
    required property QtObject _colors
    required property var _activateFn
    property bool _selectedState: false
    property Component _activeLeadingIcon: null
    property Component _trailing: trailingContent
    readonly property bool _choice: _role === Accessible.CheckBox || _role === Accessible.RadioButton
    readonly property bool _hasSupporting: _expressive && supportingText !== null
    readonly property bool _hasLeading: leadingIcon !== null || _activeLeadingIcon !== null
    readonly property bool _reveal: !leadingIcon && _activeLeadingIcon !== null
    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property QtObject _spec: Appearance.menu
    readonly property bool _available: enabled && visible
    readonly property alias hovered: input.hovered
    readonly property alias down: input.down
    readonly property alias visualFocus: input.visualFocus

    // Disabled wins even on a checked/selected item. Supporting text shares
    // the label's content color, not that of the trailing slot.
    readonly property color _containerColor: !_expressive ? "transparent" : !enabled
        ? _colors.disabledContainerColor : _selectedState ? _colors.selectedContainerColor : _colors.containerColor
    readonly property color _textColor: !enabled ? _colors.disabledTextColor
        : _selectedState ? _colors.selectedTextColor : _colors.textColor
    readonly property color _leadingColor: !enabled ? _colors.disabledLeadingIconColor
        : _selectedState ? _colors.selectedLeadingIconColor : _colors.leadingIconColor
    readonly property color _trailingColor: !_choice ? (enabled ? _colors.trailingIconColor : _colors.disabledTrailingIconColor)
        : !enabled ? _colors.disabledTrailingContentColor : _selectedState ? _colors.selectedTrailingContentColor : _colors.trailingContentColor

    readonly property real _padStart: contentPadding.start ?? 0
    readonly property real _padEnd: contentPadding.end ?? 0
    readonly property real _padTop: contentPadding.top ?? 0
    readonly property real _padBottom: contentPadding.bottom ?? 0
    readonly property real _outerX: _expressive ? _spec.padding : 0
    readonly property real _outerY: _hasSupporting ? _spec.supportingInset : 0
    readonly property real _gap: typeof horizontalArrangement === "number" ? horizontalArrangement
        : (horizontalArrangement.spacing ?? _spec.spacing)
    readonly property real _startGap: !_hasLeading ? 0 : !_expressive ? _spec.horizontalPadding
        : (horizontalArrangement.leadingSpacing ?? _gap)
    readonly property real _endGap: !_trailing ? 0 : !_expressive ? _spec.horizontalPadding
        : (horizontalArrangement.trailingSpacing ?? _gap)
    readonly property real _leadingSize: _expressive ? MenuDefaults.leadingIconSize : _spec.classicIconSize
    readonly property real _trailingSize: _expressive ? MenuDefaults.trailingIconSize : _spec.classicIconSize
    // Intrinsic measurement must not depend on the width assigned by the menu.
    readonly property real _naturalText: Math.max(textSlot.implicitWidth, supportingSlot.implicitWidth)
    readonly property real _naturalTrailing: _trailing
        ? Math.max(_trailingSize, trailingSlot.item?.implicitWidth || trailingSlot.width) : 0
    readonly property real _surfaceHeight: Math.max(_expressive ? _spec.itemHeight : _spec.targetHeight,
        _padTop + Math.max(leadingBox.height, labels.height, trailingSlot.height) + _padBottom)
    // Compose applies sizeIn to the row, inside the Expressive surface's horizontal inset.
    implicitWidth: 2 * _outerX + Math.min(_spec.maximumWidth, Math.max(_spec.minimumWidth, Math.ceil(
        _padStart + leadingBox.width + _startGap + _naturalText + _endGap + _naturalTrailing + _padEnd)))
    implicitHeight: Math.ceil(2 * _outerY + Math.max(_spec.targetHeight, _surfaceHeight))
    Layout.fillWidth: true
    Layout.minimumHeight: implicitHeight
    LayoutMirroring.childrenInherit: true
    Accessible.ignored: true

    property bool _ready: false
    Component.onCompleted: _ready = true
    function _corner(key) {
        const value = typeof _shapeSpec === "number" ? _shapeSpec : _shapeSpec[key];
        return Math.max(0, Math.min(value ?? 0, surface.width / 2, surface.height / 2));
    }
    component Spatial: NumberAnimation {
        duration: Appearance.menu.motion.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Appearance.menu.motion.curve
    }
    component Effects: NumberAnimation {
        duration: Appearance.menu.effectsMotion.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Appearance.menu.effectsMotion.curve
    }
    component Slot: Loader {
        id: slot
        required property color contentColor
        property QtObject textStyle: Appearance.menu.label
        property real iconSize: 0
        visible: active
        onLoaded: {
            if (item instanceof Text) {
                MenuDefaults._styleText(item, slot);
            } else if (item instanceof MaterialSymbol) {
                item.Accessible.ignored = true;
                if (Qt.colorEqual(item.color, "black")) item.color = Qt.binding(() => slot.contentColor);
                if (iconSize > 0 && item.iconSize === 22) item.iconSize = Qt.binding(() => slot.iconSize);
            }
        }
    }

    T.AbstractButton {
        id: input
        objectName: "menuItemInput"
        anchors.fill: parent
        focus: true
        hoverEnabled: root._available
        focusPolicy: Qt.StrongFocus
        // Keep the whole 48dp target interactive around the 44dp surface.
        leftInset: root._outerX
        rightInset: root._outerX
        topInset: root._outerY + Math.max(0, (root._spec.targetHeight - root._surfaceHeight) / 2)
        bottomInset: topInset
        leftPadding: leftInset + (root._rtl ? root._padEnd : root._padStart)
        rightPadding: rightInset + (root._rtl ? root._padStart : root._padEnd)
        topPadding: topInset + root._padTop
        bottomPadding: bottomInset + root._padBottom
        Accessible.role: root._role
        Accessible.checkable: root._choice
        Accessible.checked: root._selectedState
        Accessible.selected: root._role === Accessible.RadioButton && root._selectedState
        Accessible.name: root.Accessible.name || (textSlot.item instanceof Text ? textSlot.item.text : "")
        Accessible.description: root.Accessible.description || [
            supportingSlot.item instanceof Text ? supportingSlot.item.text : "",
            trailingSlot.item instanceof Text ? trailingSlot.item.text : trailingSlot.item?._description
        ].filter(Boolean).join(", ")

        HoverHandler { enabled: root._available; cursorShape: Qt.PointingHandCursor }
        PointHandler {
            enabled: root._available
            onActiveChanged: if (active) input.focusReason = Qt.MouseFocusReason
        }
        onClicked: if (root._available && typeof root._activateFn === "function") root._activateFn()
        onPressed: itemRipple.startAt(pressX - surface.x, pressY - surface.y)
        onReleased: itemRipple.finish()
        onCanceled: itemRipple.clear()
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                input.focusReason = Qt.TabFocusReason;
            if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter) return;
            event.accepted = true;
            if (!event.isAutoRepeat) input.click();
        }

        Binding { target: root.interactionSource; when: !!target; property: "hovered"; value: root._available && input.hovered }
        Binding { target: root.interactionSource; when: !!target; property: "focused"; value: root._available && input.visualFocus }
        Binding { target: root.interactionSource; when: !!target; property: "pressed"; value: root._available && input.down }

        background: Rectangle {
            id: surface
            objectName: "menuItemSurface"
            color: root._containerColor
            topLeftRadius: root._corner(root._rtl ? "topEnd" : "topStart")
            topRightRadius: root._corner(root._rtl ? "topStart" : "topEnd")
            bottomRightRadius: root._corner(root._rtl ? "bottomStart" : "bottomEnd")
            bottomLeftRadius: root._corner(root._rtl ? "bottomEnd" : "bottomStart")
            Behavior on topLeftRadius { enabled: root._ready && root.visible; Spatial {} }
            Behavior on topRightRadius { enabled: root._ready && root.visible; Spatial {} }
            Behavior on bottomRightRadius { enabled: root._ready && root.visible; Spatial {} }
            Behavior on bottomLeftRadius { enabled: root._ready && root.visible; Spatial {} }
            Behavior on color {
                enabled: root._ready && root.visible
                ColorAnimation {
                    duration: Appearance.menu.effectsMotion.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Appearance.menu.effectsMotion.curve
                }
            }

            StateLayer {
                objectName: "menuItemState"
                anchors.fill: parent
                enabled: root._available
                topLeftRadius: surface.topLeftRadius
                topRightRadius: surface.topRightRadius
                bottomRightRadius: surface.bottomRightRadius
                bottomLeftRadius: surface.bottomLeftRadius
                hovered: input.hovered
                focused: input.visualFocus
                color: root._textColor
            }
            RippleEffect {
                id: itemRipple
                objectName: "menuItemRipple"
                anchors.fill: parent
                enabled: root._available
                topLeftRadius: surface.topLeftRadius
                topRightRadius: surface.topRightRadius
                bottomRightRadius: surface.bottomRightRadius
                bottomLeftRadius: surface.bottomLeftRadius
                color: root._textColor
            }
            Rectangle {
                objectName: "menuItemFocus"
                visible: root._available && input.visualFocus
                anchors.fill: parent
                anchors.margins: root._spec.focusInset
                topLeftRadius: Math.max(0, surface.topLeftRadius - anchors.margins)
                topRightRadius: Math.max(0, surface.topRightRadius - anchors.margins)
                bottomRightRadius: Math.max(0, surface.bottomRightRadius - anchors.margins)
                bottomLeftRadius: Math.max(0, surface.bottomLeftRadius - anchors.margins)
                color: "transparent"
                border.width: root._spec.focusThickness
                border.color: root._spec.focusColor
            }
        }

        contentItem: Item {
            id: row
            readonly property real freeWidth: Math.max(0, width - leadingBox.width - root._startGap - root._endGap)
            readonly property real trailingWidth: Math.min(root._naturalTrailing,
                freeWidth - Math.min(root._naturalText, freeWidth / 2))

            Item {
                id: leadingBox
                // Only the selected-only icon expands. Two supplied icons swap
                // in place; with neither supplied there is no placeholder.
                property real expansion: root._reveal && !root._selectedState ? 0 : 1
                readonly property real fullWidth: Math.max(root._leadingSize, leadingSlot.width)
                x: root._rtl ? row.width - width : 0
                width: root._hasLeading ? Math.max(0, expansion * fullWidth) : 0
                height: leadingSlot.height
                anchors.verticalCenter: parent.verticalCenter
                clip: root._reveal
                Behavior on expansion { enabled: root._ready && root.visible && root._reveal; Spatial {} }

                Slot {
                    id: leadingSlot
                    objectName: "menuItemLeading"
                    x: (leadingBox.fullWidth - width) / 2 + (root._rtl ? 0 : leadingBox.width - leadingBox.fullWidth)
                    active: root._hasLeading && (!root._reveal || root._selectedState || leadingBox.expansion !== 0 || opacity > 0)
                    sourceComponent: root._activeLeadingIcon && (root._selectedState || root._reveal)
                        ? root._activeLeadingIcon : root.leadingIcon
                    opacity: root._reveal && !root._selectedState ? 0 : 1
                    Behavior on opacity { enabled: root._ready && root.visible && root._reveal; Effects {} }
                    contentColor: root._leadingColor
                    iconSize: root._leadingSize
                }
            }

            Item {
                id: labels
                x: root._rtl ? row.trailingWidth + root._endGap : leadingBox.width + root._startGap
                width: Math.max(0, row.freeWidth - row.trailingWidth)
                height: textSlot.height + supportingSlot.height
                anchors.verticalCenter: parent.verticalCenter
                Slot {
                    id: textSlot
                    objectName: "menuItemText"
                    width: parent.width
                    sourceComponent: root.text
                    contentColor: root._textColor
                }
                Slot {
                    id: supportingSlot
                    objectName: "menuItemSupporting"
                    active: root._hasSupporting
                    y: textSlot.height
                    width: parent.width
                    sourceComponent: root.supportingText
                    contentColor: root._textColor
                    textStyle: Appearance.menu.supporting
                }
            }
            Slot {
                id: trailingSlot
                objectName: "menuItemTrailing"
                active: root._trailing !== null
                onLoaded: {
                    if (item instanceof Text || item.implicitWidth > 0) {
                        const caption = item;
                        caption.width = Qt.binding(() => Math.min(caption.implicitWidth, row.trailingWidth));
                    }
                }
                x: (root._rtl ? 0 : row.width - row.trailingWidth) + (row.trailingWidth - width) / 2
                anchors.verticalCenter: parent.verticalCenter
                sourceComponent: root._trailing
                contentColor: root._trailingColor
                textStyle: Appearance.menu.trailing
                iconSize: root._trailingSize
            }
        }
    }
}
