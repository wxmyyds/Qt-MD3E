pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Icons
import MD3E.Theme

T.AbstractButton {
    id: root

    required property var onClick
    property var shape: IconButtonDefaults.standardShape
    property IconButtonShapes shapes: null
    property IconButtonColors colors: IconButtonDefaults.iconButtonColors()
    property var border: null
    property QtObject interactionSource: null
    property size containerSize: IconButtonDefaults.smallContainerSize()
    default property alias content: holder.data

    readonly property real _cw: containerSize.width
    readonly property real _ch: containerSize.height
    readonly property real _defaultIconSize: IconButtonDefaults.iconSizeFor(_ch)
    readonly property color _hostContentColor: {
        for (let p = parent; p; p = p.parent) {
            if ("_toolbarPalette" in p && p._toolbarPalette) return p._toolbarPalette.contentColor;
            if ("contentColor" in p && p.contentColor !== undefined) return p.contentColor;
        }
        return colors.contentColor;
    }
    readonly property color _resolvedContentColor: !enabled ? colors.disabledContentColor
        : colors._followHostContentColor ? _hostContentColor : colors.contentColor
    readonly property color _resolvedContainerColor: enabled ? colors.containerColor : colors.disabledContainerColor
    readonly property var _targetShape: shapes ? (enabled && down ? shapes.pressedShape : shapes.shape) : shape

    implicitWidth: Math.max(Appearance.iconButton.minimumTarget, _cw)
    implicitHeight: Math.max(Appearance.iconButton.minimumTarget, _ch)
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    leftInset: Math.max(0, (width - _cw) / 2)
    rightInset: leftInset
    topInset: Math.max(0, (height - _ch) / 2)
    bottomInset: topInset
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.Button
    Keys.forwardTo: [surface]
    LayoutMirroring.childrenInherit: true

    property var _styledItems: []

    onClicked: if (typeof onClick === "function") onClick()

    PointHandler { onActiveChanged: if (active) root.focusReason = Qt.MouseFocusReason }
    HoverHandler { cursorShape: Qt.PointingHandCursor }
    Binding { target: root.interactionSource; when: !!target; property: "hovered"; value: root.enabled && root.hovered }
    Binding { target: root.interactionSource; when: !!target; property: "focused"; value: root.enabled && root.visualFocus }
    Binding { target: root.interactionSource; when: !!target; property: "pressed"; value: root.enabled && root.down }

    function _pruneStyledItems() {
        _styledItems = _styledItems.filter(item => Qt.isQtObject(item));
    }

    function _styleChildren() {
        if (_styledItems.length > holder.children.length)
            Qt.callLater(_pruneStyledItems);
        for (let i = 0; i < holder.children.length; ++i) {
            const child = holder.children[i];
            if (!child || child instanceof Repeater || _styledItems.includes(child)) continue;
            _styledItems.push(child);
            child.Accessible.ignored = true;
            child.anchors.centerIn = holder;
            if (child instanceof MaterialSymbol) {
                if (Qt.colorEqual(child.color, "#000000"))
                    child.color = Qt.binding(() => root._resolvedContentColor);
                if (child.iconSize === 22)
                    child.iconSize = Qt.binding(() => root._defaultIconSize);
            } else if (child instanceof Text) {
                if (Qt.colorEqual(child.color, "#000000"))
                    child.color = Qt.binding(() => root._resolvedContentColor);
            }
        }
    }

    background: ButtonSurface {
        id: surface
        objectName: "iconButtonSurface"
        control: root
        tokens: Appearance.iconButton
        stateLayerColor: root._resolvedContentColor
        rippleColor: root._resolvedContentColor
        targetShape: root._targetShape
        shapeMotion: Appearance.animation.expressiveEffects
        color: root._resolvedContainerColor
        border.width: root.border ? (root.border.width ?? 0) : 0
        border.color: root.border ? (root.border.color ?? "transparent") : "transparent"
    }

    contentItem: Item {
        id: holder
        readonly property color contentColor: root._resolvedContentColor
        readonly property real iconSize: root._defaultIconSize
        onChildrenChanged: root._styleChildren()
    }
    Component.onCompleted: _styleChildren()
}
