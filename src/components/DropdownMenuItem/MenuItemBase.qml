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
    property Component activeLeadingIcon: null
    property Component trailingIcon: null
    property Component trailingContent: null
    property Component supportingText: null
    property var contentPadding: _expressive
        ? MenuDefaults.dropdownMenuSelectableItemContentPadding
        : MenuDefaults.dropdownMenuItemContentPadding
    property QtObject interactionSource: null

    property bool _expressive: false
    property bool _checkableMode: false
    property bool _selectableMode: false
    property bool _selectedState: false
    property var _activateFn: null
    property var _shapeSpec: 0
    property MenuItemColors _classicColors: null
    property SelectableMenuItemColors _selectableColors: null

    readonly property alias hovered: input.hovered
    readonly property alias down: input.down
    readonly property alias visualFocus: input.visualFocus

    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property Component _effTrailing: trailingContent ? trailingContent : trailingIcon
    readonly property Component _effLeading: (_selectedState && activeLeadingIcon)
        ? activeLeadingIcon
        : (_selectedState && (_checkableMode || _selectableMode) && !leadingIcon ? defaultCheckIcon : leadingIcon)

    readonly property color _containerColor: _selectableColors
        ? _selectableColors.resolveContainer(enabled, _selectedState)
        : "transparent"
    readonly property color _textColor: _selectableColors
        ? _selectableColors.resolveText(enabled, _selectedState)
        : (_classicColors ? _classicColors.resolveText(enabled) : Theme.colors.onSurface)
    readonly property color _leadingColor: _selectableColors
        ? _selectableColors.resolveLeading(enabled, _selectedState)
        : (_classicColors ? _classicColors.resolveLeading(enabled) : Theme.colors.onSurfaceVariant)
    readonly property color _trailingColor: _selectableColors
        ? _selectableColors.resolveTrailing(enabled, _selectedState)
        : (_classicColors ? _classicColors.resolveTrailing(enabled) : Theme.colors.onSurfaceVariant)

    readonly property real _padStart: contentPadding?.start ?? 12
    readonly property real _padEnd: contentPadding?.end ?? 12
    readonly property real _padTop: contentPadding?.top ?? (_expressive ? 12 : 0)
    readonly property real _padBot: contentPadding?.bottom ?? (_expressive ? 12 : 0)
    readonly property real _gap: 12

    property bool _ready: false
    Component.onCompleted: _ready = true

    function _corner(spec, key, fallbackKey) {
        const limit = Math.min(width, height) / 2;
        if (typeof spec === "number") return Math.max(0, Math.min(spec, limit));
        if (spec && typeof spec === "object") {
            let v = spec[key];
            if (v === undefined && fallbackKey) v = spec[fallbackKey];
            return Math.max(0, Math.min(v ?? 0, limit));
        }
        return 0;
    }

    property real _tl: _corner(_shapeSpec, _rtl ? "topEnd" : "topStart", "topLeft")
    property real _tr: _corner(_shapeSpec, _rtl ? "topStart" : "topEnd", "topRight")
    property real _br: _corner(_shapeSpec, _rtl ? "bottomStart" : "bottomEnd", "bottomRight")
    property real _bl: _corner(_shapeSpec, _rtl ? "bottomEnd" : "bottomStart", "bottomLeft")

    component CornerAnim: NumberAnimation {
        duration: Appearance.fastSpatial.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Appearance.fastSpatial.curve
    }
    Behavior on _tl { enabled: root._ready; CornerAnim {} }
    Behavior on _tr { enabled: root._ready; CornerAnim {} }
    Behavior on _br { enabled: root._ready; CornerAnim {} }
    Behavior on _bl { enabled: root._ready; CornerAnim {} }

    implicitWidth: Math.min(280, Math.max(112, Math.ceil(
        _padStart
        + (_effLeading ? 20 + _gap : 0)
        + Math.max(textSlot.implicitWidth, supportingSlot.implicitWidth)
        + (_effTrailing ? _gap + trailingSlot.implicitWidth : 0)
        + _padEnd
    )))
    implicitHeight: Math.max(48, Math.ceil(_padTop + Math.max(20, textCol.implicitHeight) + _padBot))
    Layout.fillWidth: true
    Accessible.ignored: true

    Component {
        id: defaultCheckIcon
        MaterialSymbol { text: "check"; iconSize: 20 }
    }

    function _styleSlot(item, colorFn, styleObj, defaultIconSz) {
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
            item.font.family = Qt.binding(() => styleObj.family);
            item.font.pixelSize = Qt.binding(() => styleObj.pixelSize);
            item.font.weight = Qt.binding(() => styleObj.weight);
            item.font.letterSpacing = Qt.binding(() => styleObj.letterSpacing);
            item.elide = Text.ElideRight;
        }
    }

    T.AbstractButton {
        id: input
        objectName: "menuItemInput"
        anchors.fill: parent
        focus: true
        enabled: root.enabled
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        Accessible.role: root._checkableMode ? Accessible.CheckBox : (root._selectableMode ? Accessible.RadioButton : Accessible.MenuItem)
        Accessible.checkable: root._checkableMode || root._selectableMode
        Accessible.checked: root._selectedState
        Accessible.name: root.Accessible.name || (textSlot.item instanceof Text ? textSlot.item.text : "")

        HoverHandler { enabled: root.enabled; cursorShape: Qt.PointingHandCursor }
        PointHandler {
            enabled: root.enabled
            onActiveChanged: if (active) input.focusReason = Qt.MouseFocusReason
        }

        onClicked: {
            if (typeof root._activateFn === "function")
                root._activateFn();
        }
        onPressed: itemRipple.startAt(pressX, pressY)
        onReleased: itemRipple.finish()
        onCanceled: itemRipple.clear()

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                input.focusReason = Qt.TabFocusReason;
            if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter) return;
            event.accepted = true;
            if (!event.isAutoRepeat) input.click();
        }

        Binding { target: root.interactionSource; when: !!target; property: "hovered"; value: root.enabled && input.hovered }
        Binding { target: root.interactionSource; when: !!target; property: "focused"; value: root.enabled && input.visualFocus }
        Binding { target: root.interactionSource; when: !!target; property: "pressed"; value: root.enabled && input.down }

        background: Rectangle {
            objectName: "menuItemSurface"
            color: root._containerColor
            topLeftRadius: root._tl
            topRightRadius: root._tr
            bottomRightRadius: root._br
            bottomLeftRadius: root._bl

            StateLayer {
                objectName: "menuItemState"
                anchors.fill: parent
                topLeftRadius: parent.topLeftRadius
                topRightRadius: parent.topRightRadius
                bottomRightRadius: parent.bottomRightRadius
                bottomLeftRadius: parent.bottomLeftRadius
                hovered: root.enabled && input.hovered
                focused: root.enabled && input.visualFocus
                color: root._textColor
            }

            RippleEffect {
                id: itemRipple
                objectName: "menuItemRipple"
                anchors.fill: parent
                enabled: root.enabled && root.visible
                topLeftRadius: parent.topLeftRadius
                topRightRadius: parent.topRightRadius
                bottomRightRadius: parent.bottomRightRadius
                bottomLeftRadius: parent.bottomLeftRadius
                color: root._textColor
            }

            Rectangle {
                objectName: "menuItemFocus"
                visible: root.enabled && input.visualFocus
                anchors.fill: parent
                anchors.margins: 2
                topLeftRadius: Math.max(0, parent.topLeftRadius - 2)
                topRightRadius: Math.max(0, parent.topRightRadius - 2)
                bottomRightRadius: Math.max(0, parent.bottomRightRadius - 2)
                bottomLeftRadius: Math.max(0, parent.bottomLeftRadius - 2)
                color: "transparent"
                border.width: Appearance.menu.focusThickness
                border.color: Theme.colors.secondary
            }
        }

        contentItem: Item {
            LayoutMirroring.enabled: root._rtl
            LayoutMirroring.childrenInherit: true

            Loader {
                id: leadingSlot
                objectName: "menuItemLeading"
                active: root._effLeading !== null
                visible: active
                width: 20
                height: 20
                anchors.left: parent.left
                anchors.leftMargin: root._padStart
                anchors.verticalCenter: parent.verticalCenter
                sourceComponent: root._effLeading
                readonly property color contentColor: root._leadingColor
                onLoaded: root._styleSlot(item, () => root._leadingColor, Typography.labelLarge, 20)
            }

            Column {
                id: textCol
                readonly property real leftOff: root._padStart + (leadingSlot.visible ? 20 + root._gap : 0)
                readonly property real rightOff: root._padEnd + (trailingSlot.visible ? trailingSlot.width + root._gap : 0)
                anchors.left: parent.left
                anchors.leftMargin: leftOff
                anchors.right: parent.right
                anchors.rightMargin: rightOff
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                Loader {
                    id: textSlot
                    objectName: "menuItemText"
                    width: parent.width
                    sourceComponent: root.text
                    readonly property color contentColor: root._textColor
                    onLoaded: {
                        root._styleSlot(item, () => root._textColor, Typography.labelLarge, 0);
                        if (item instanceof Text) item.width = Qt.binding(() => textSlot.width);
                    }
                }

                Loader {
                    id: supportingSlot
                    objectName: "menuItemSupporting"
                    active: root.supportingText !== null
                    visible: active
                    width: parent.width
                    sourceComponent: root.supportingText
                    readonly property color contentColor: root._trailingColor
                    onLoaded: {
                        root._styleSlot(item, () => root._trailingColor, Typography.bodyMedium, 0);
                        if (item instanceof Text) item.width = Qt.binding(() => supportingSlot.width);
                    }
                }
            }

            Loader {
                id: trailingSlot
                objectName: "menuItemTrailing"
                active: root._effTrailing !== null
                visible: active
                anchors.right: parent.right
                anchors.rightMargin: root._padEnd
                anchors.verticalCenter: parent.verticalCenter
                sourceComponent: root._effTrailing
                readonly property color contentColor: root._trailingColor
                onLoaded: root._styleSlot(item, () => root._trailingColor, Typography.labelLarge, 24)
            }
        }
    }
}
