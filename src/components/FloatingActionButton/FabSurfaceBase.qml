pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Icons
import MD3E.Theme

T.AbstractButton {
    id: root

    required property var onClick
    property var shape: FloatingActionButtonDefaults.shape
    property color containerColor: FloatingActionButtonDefaults.containerColor
    property color contentColor: FloatingActionButtonDefaults.contentColorFor(containerColor)
    property FloatingActionButtonElevation elevation: FloatingActionButtonDefaults.elevation()
    property QtObject interactionSource: null
    required property var _token
    default property alias content: holder.data

    readonly property real _targetElevation: elevation
        ? elevation.resolve(hovered, visualFocus, down) : 0

    implicitWidth: _token.height
    implicitHeight: _token.height
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    padding: 0
    checkable: false
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.Button
    Keys.forwardTo: [surface]
    LayoutMirroring.childrenInherit: true

    property var _styledItems: []

    onClicked: if (typeof onClick === "function") onClick()

    PointHandler { onActiveChanged: if (active) root.focusReason = Qt.MouseFocusReason }
    HoverHandler { cursorShape: Qt.PointingHandCursor }
    Binding { target: root.interactionSource; when: !!target; property: "hovered"; value: root.hovered }
    Binding { target: root.interactionSource; when: !!target; property: "focused"; value: root.visualFocus }
    Binding { target: root.interactionSource; when: !!target; property: "pressed"; value: root.down }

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
                    child.color = Qt.binding(() => root.contentColor);
                if (child.iconSize === 22)
                    child.iconSize = Qt.binding(() => root._token.icon);
            } else if (child instanceof Text) {
                if (Qt.colorEqual(child.color, "#000000"))
                    child.color = Qt.binding(() => root.contentColor);
            }
        }
    }

    background: ButtonSurface {
        id: surface
        objectName: "fabSurface"
        control: root
        tokens: Appearance.fab
        stateLayerColor: root.contentColor
        rippleColor: root.contentColor
        targetShape: root.shape
        animateSurface: false
        color: root.containerColor

        SurfaceShadow {
            objectName: "fabShadow"
            targetElevation: root._targetElevation
            topLeftCorner: surface.topLeftRadius
            topRightCorner: surface.topRightRadius
            bottomRightCorner: surface.bottomRightRadius
            bottomLeftCorner: surface.bottomLeftRadius
            tint: Theme.colors.shadow
        }
    }

    contentItem: Item {
        id: holder
        readonly property color contentColor: root.contentColor
        readonly property real iconSize: root._token.icon
        onChildrenChanged: root._styleChildren()
    }
    Component.onCompleted: _styleChildren()
}
