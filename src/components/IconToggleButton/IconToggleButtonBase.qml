pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Icons
import MD3E.Theme

FocusScope {
    id: root

    required property bool checked
    required property var onCheckedChange
    property var shape: IconButtonDefaults.standardShape
    property IconToggleButtonShapes shapes: null
    property IconToggleButtonColors colors: IconButtonDefaults.iconToggleButtonColors()
    property var border: null
    property QtObject interactionSource: null
    property size containerSize: IconButtonDefaults.smallContainerSize()
    default property alias content: holder.data

    readonly property alias hovered: input.hovered
    readonly property alias background: input.background
    readonly property alias down: input.down
    readonly property alias visualFocus: input.visualFocus

    readonly property real _cw: containerSize.width
    readonly property real _ch: containerSize.height
    readonly property real _defaultIconSize: IconButtonDefaults.iconSizeFor(_ch)
    readonly property QtObject _toolbar: {
        for (let p = parent; p; p = p.parent)
            if ("_toolbarPalette" in p) return p._toolbarPalette;
        return null;
    }
    readonly property color _resolvedContentColor: {
        if (!enabled) return colors.disabledContentColor;
        if (colors._followToolbarColors && _toolbar)
            return checked ? _toolbar.selectedContentColor : _toolbar.contentColor;
        return checked ? colors.checkedContentColor : colors.contentColor;
    }
    readonly property color _resolvedContainerColor: {
        if (!enabled) return colors.disabledContainerColor;
        if (colors._followToolbarColors && _toolbar)
            return checked ? _toolbar.selectedContainerColor : "transparent";
        return checked ? colors.checkedContainerColor : colors.containerColor;
    }
    readonly property var _targetShape: shapes
        ? (enabled && input.down ? shapes.pressedShape : checked ? shapes.checkedShape : shapes.shape)
        : shape

    implicitWidth: Math.max(Appearance.iconButton.minimumTarget, _cw)
    implicitHeight: Math.max(Appearance.iconButton.minimumTarget, _ch)
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Accessible.ignored: true
    LayoutMirroring.childrenInherit: true

    property var _styledItems: []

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

    T.AbstractButton {
        id: input
        objectName: "iconToggleButtonInput"
        anchors.fill: parent
        focus: true
        enabled: root.enabled && root.visible
        leftInset: Math.max(0, (width - root._cw) / 2)
        rightInset: leftInset
        topInset: Math.max(0, (height - root._ch) / 2)
        bottomInset: topInset
        padding: 0
        checkable: false
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        Accessible.role: Accessible.CheckBox
        Accessible.checkable: true
        Accessible.checked: root.checked
        Accessible.name: root.Accessible.name
        Keys.forwardTo: [surface]

        onClicked: if (typeof root.onCheckedChange === "function") root.onCheckedChange(!root.checked)

        PointHandler { onActiveChanged: if (active) input.focusReason = Qt.MouseFocusReason }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        Binding { target: root.interactionSource; when: !!target; property: "hovered"; value: root.enabled && input.hovered }
        Binding { target: root.interactionSource; when: !!target; property: "focused"; value: root.enabled && input.visualFocus }
        Binding { target: root.interactionSource; when: !!target; property: "pressed"; value: root.enabled && input.down }

        background: ButtonSurface {
            id: surface
            objectName: "iconToggleButtonSurface"
            control: input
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
    }
    Component.onCompleted: _styleChildren()
}
