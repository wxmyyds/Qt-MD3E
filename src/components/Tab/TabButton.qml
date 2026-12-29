pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme

FocusScope {
    id: root

    required property bool selected
    required property var onClick
    property color selectedContentColor: _row ? _row.contentColor : _spec.primaryContentColor
    property color unselectedContentColor: selectedContentColor
    property QtObject interactionSource: null

    property Component _label
    property Component _symbol
    property Component _custom
    property bool _leading: false
    readonly property QtObject _spec: Appearance.tabs
    readonly property Item _row: parent && "tabStrip" in parent ? parent.tabStrip : null
    readonly property int _index: _row ? _row._items.indexOf(root) : -1
    readonly property var _bounds: _row?._positions[_index]
    readonly property bool _stacked: !_leading && !!_label && !!_symbol && !_custom
    readonly property real _iconWidth: _symbol ? _spec.iconSize : 0
    readonly property real _stackedGap: 4
    readonly property real _prefix: _leading ? _iconWidth + _spec.inlineSpacing : 0
    readonly property real _naturalWidth: _custom ? custom.implicitWidth
        : Math.max(_iconWidth, _prefix + (label.item?.implicitWidth ?? 0))

    function _measure(available) {
        if (_custom) return Math.min(available, _naturalWidth);
        const inner = Math.max(_iconWidth, available - 2 * _spec.horizontalPadding);
        return Math.min(available, _naturalWidth, inner);
    }

    readonly property real _contentWidth: _measure(width)
    readonly property bool _keyboardFocus: input.visualFocus
    readonly property real _contentHeight: _custom ? custom.height : _stacked
        ? _iconWidth + _stackedGap + label.height : Math.max(_iconWidth, label.height)
    property color _activeColor: selected ? selectedContentColor : unselectedContentColor
    readonly property color _color: enabled ? _activeColor : ColorScheme.applyAlpha(_spec.disabledColor, _spec.disabledOpacity)
    property bool _ready: false
    Component.onCompleted: _ready = true
    Behavior on _activeColor {
        enabled: root._ready && root.visible && root.enabled
        ColorAnimation {
            readonly property QtObject motion: root.selected ? root._spec.selectMotion : root._spec.deselectMotion
            duration: motion.duration
            easing.type: motion.type
            easing.bezierCurve: motion.bezierCurve
        }
    }

    implicitWidth: _naturalWidth + 2 * _spec.horizontalPadding
    implicitHeight: Math.max(_stacked ? _spec.stackedHeight : _spec.height, _contentHeight)
    x: _bounds?.left ?? 0
    width: _bounds?.width ?? implicitWidth
    height: _row ? _row.height : implicitHeight
    Accessible.ignored: true
    LayoutMirroring.childrenInherit: true
    function _focus(reason) { input.forceActiveFocus(reason); }

    T.AbstractButton {
        id: input
        objectName: "tabInput"
        anchors.fill: parent
        focus: true
        focusPolicy: Qt.StrongFocus
        hoverEnabled: true
        Accessible.role: Accessible.PageTab
        Accessible.name: root.Accessible.name || label.item?.text || ""
        Accessible.description: root.Accessible.description
        Accessible.selected: root.selected
        Accessible.selectable: true
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        PointHandler { onActiveChanged: if (active) input.focusReason = Qt.MouseFocusReason }
        onClicked: if (typeof root.onClick === "function") root.onClick()
        onVisualFocusChanged: if (visualFocus && root._row) root._row._reveal(root._index, false)
        onPressed: ripple.startAt(pressX, pressY)
        onReleased: ripple.finish()
        onCanceled: ripple.clear()
        onVisibleChanged: if (!visible) ripple.clear()
        Keys.onPressed: event => {
            if (root._row && [Qt.Key_Left, Qt.Key_Right, Qt.Key_Home, Qt.Key_End].includes(event.key)) {
                root._row._navigate(root, event.key);
                event.accepted = true;
            } else if ([Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter].includes(event.key)) {
                focusReason = Qt.TabFocusReason;
                if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    event.accepted = true;
                    if (!event.isAutoRepeat) click();
                }
            }
        }
        background: Item {
            StateLayer {
                objectName: "tabState"
                anchors.fill: parent
                color: root.selected ? root.selectedContentColor : root._spec.interactionColor
                hovered: input.hovered
                focused: input.visualFocus
            }
            RippleEffect {
                id: ripple
                objectName: "tabRipple"
                anchors.fill: parent
                color: root.selectedContentColor
            }
        }
        contentItem: Item {
            clip: true
            Loader {
                id: icon
                objectName: "tabIcon"
                sourceComponent: root._custom ? null : root._symbol
                width: root._iconWidth
                height: width
                x: (parent.width - root._contentWidth) / 2 + (root._leading && input.mirrored
                    ? root._contentWidth - width : (root._leading ? 0 : (root._contentWidth - width) / 2))
                y: root._stacked ? label.y - root._stackedGap - height : (parent.height - height) / 2
                onLoaded: {
                    item.Accessible.ignored = true;
                    if ("iconSize" in item) item.iconSize = Qt.binding(() => icon.width);
                    if ("color" in item) item.color = Qt.binding(() => root._color);
                }
            }
            Loader {
                id: label
                objectName: "tabLabel"
                sourceComponent: root._custom ? null : root._label
                x: (parent.width - width + (input.mirrored ? -1 : 1) * root._prefix) / 2
                readonly property bool _twoLines: (item instanceof Text) && item.lineCount > 1
                readonly property real _bottomMargin: _twoLines ? 6 : 10
                y: root._stacked
                    ? Math.max(root._iconWidth + root._stackedGap + 4, parent.height - height - _bottomMargin)
                    : (parent.height - height) / 2
                width: Math.min(item?.implicitWidth ?? 0, Math.max(0, root._contentWidth - root._prefix))
                height: item ? Math.max(root._spec.lineHeight, item.implicitHeight) : 0
                onLoaded: {
                    item.Accessible.ignored = true;
                    if ("color" in item) item.color = Qt.binding(() => root._color);
                    if (!(item instanceof Text)) return;
                    item.font.family = Qt.binding(() => root._spec.typography.family);
                    item.font.pixelSize = Qt.binding(() => root._spec.typography.pixelSize);
                    item.font.weight = Qt.binding(() => root._spec.typography.weight);
                    item.font.letterSpacing = Qt.binding(() => root._spec.typography.letterSpacing);
                    item.horizontalAlignment = Text.AlignHCenter;
                    item.verticalAlignment = Text.AlignVCenter;
                    item.lineHeightMode = Text.FixedHeight;
                    item.lineHeight = Qt.binding(() => root._spec.lineHeight);
                    item.wrapMode = Text.Wrap;
                    item.maximumLineCount = 2;
                    item.elide = Text.ElideRight;
                }
            }
            Loader {
                id: custom
                anchors.centerIn: parent
                sourceComponent: root._custom
                readonly property color contentColor: root._color
            }
        }
    }
    Rectangle {
        objectName: "tabFocus"
        anchors.fill: parent
        anchors.margins: root._spec.focusInset
        visible: root.enabled && input.visualFocus
        color: "transparent"
        radius: root._spec.focusRadius
        border.width: root._spec.focusThickness
        border.color: root._spec.focusColor
        antialiasing: true
        Accessible.ignored: true
    }
    Binding { target: root.interactionSource; when: !!target; property: "hovered"; value: input.hovered && root.enabled }
    Binding { target: root.interactionSource; when: !!target; property: "focused"; value: input.visualFocus && root.enabled }
    Binding { target: root.interactionSource; when: !!target; property: "pressed"; value: input.down && root.enabled }
}
