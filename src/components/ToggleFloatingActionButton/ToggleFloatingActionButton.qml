pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Icons
import MD3E.Theme

Item {
    id: root

    required property bool checked
    required property var onCheckedChange
    property var containerColor: ToggleFloatingActionButtonDefaults.containerColor()
    property int contentAlignment: Qt.AlignBottom | Qt.AlignRight
    property var containerSize: ToggleFloatingActionButtonDefaults.containerSize()
    property var containerCornerRadius: ToggleFloatingActionButtonDefaults.containerCornerRadius()
    property var iconColor: ToggleFloatingActionButtonDefaults.iconColor()
    property var iconSize: ToggleFloatingActionButtonDefaults.iconSize()
    property QtObject interactionSource: null
    default property alias content: holder.data

    property real checkedProgress: checked ? 1 : 0
    property bool _ready: false
    Component.onCompleted: {
        _styleChildren();
        _ready = true;
    }
    Behavior on checkedProgress {
        enabled: root._ready
        NumberAnimation {
            duration: Appearance.fabMenu.itemMotion.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Appearance.fabMenu.itemMotion.curve
        }
    }

    readonly property real _clampedProgress: Math.max(0, Math.min(1, checkedProgress))
    readonly property real _initialSize: typeof containerSize === "function" ? containerSize(0) : Number(containerSize)
    readonly property real _finalSize: typeof containerSize === "function" ? containerSize(1) : Number(containerSize)
    readonly property real _maxSize: Math.max(_initialSize, _finalSize)
    readonly property real _currentSize: Math.max(24, typeof containerSize === "function" ? containerSize(checkedProgress) : Number(containerSize))
    readonly property real _currentRadius: Math.max(0, typeof containerCornerRadius === "function" ? containerCornerRadius(_clampedProgress) : Number(containerCornerRadius))
    readonly property color _currentContainerColor: typeof containerColor === "function" ? containerColor(_clampedProgress) : containerColor
    readonly property color _currentIconColor: typeof iconColor === "function" ? iconColor(_clampedProgress) : iconColor
    readonly property real _currentIconSize: typeof iconSize === "function" ? iconSize(_clampedProgress) : Number(iconSize)
    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property bool _alignEnd: (contentAlignment & Qt.AlignRight) !== 0
    readonly property bool _alignStart: (contentAlignment & Qt.AlignLeft) !== 0
    readonly property bool _alignBottom: (contentAlignment & Qt.AlignBottom) !== 0
    readonly property bool _alignTop: (contentAlignment & Qt.AlignTop) !== 0

    implicitWidth: _maxSize
    implicitHeight: _maxSize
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
                    child.color = Qt.binding(() => root._currentIconColor);
                if (child.iconSize === 22)
                    child.iconSize = Qt.binding(() => root._currentIconSize);
            }
        }
    }

    T.AbstractButton {
        id: button
        objectName: "toggleFabButton"
        width: root._currentSize
        height: root._currentSize
        x: {
            if (root._alignEnd) return root._rtl ? 0 : root.width - width;
            if (root._alignStart) return root._rtl ? root.width - width : 0;
            return (root.width - width) / 2;
        }
        y: {
            if (root._alignBottom) return root.height - height;
            if (root._alignTop) return 0;
            return (root.height - height) / 2;
        }
        padding: 0
        checkable: false
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        Accessible.role: Accessible.CheckBox
        Accessible.checkable: true
        Accessible.checked: root.checked
        Accessible.name: root.Accessible.name
        Accessible.description: root.Accessible.description
        Keys.forwardTo: [surface]
        onClicked: if (typeof root.onCheckedChange === "function") root.onCheckedChange(!root.checked)

        PointHandler { onActiveChanged: if (active) button.focusReason = Qt.MouseFocusReason }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        Binding { target: root.interactionSource; when: !!target; property: "hovered"; value: button.hovered }
        Binding { target: root.interactionSource; when: !!target; property: "focused"; value: button.visualFocus }
        Binding { target: root.interactionSource; when: !!target; property: "pressed"; value: button.down }

        background: ButtonSurface {
            id: surface
            objectName: "toggleFabSurface"
            control: button
            tokens: Appearance.fab
            stateLayerColor: root._currentIconColor
            rippleColor: root._currentIconColor
            targetShape: root._currentRadius
            animateSurface: false
            color: root._currentContainerColor

            SurfaceShadow {
                objectName: "toggleFabShadow"
                targetElevation: button.hovered && !button.down && !button.visualFocus
                    ? Appearance.fab.hoveredElevation : Appearance.fab.restingElevation
                topLeftCorner: surface.topLeftRadius
                topRightCorner: surface.topRightRadius
                bottomRightCorner: surface.bottomRightRadius
                bottomLeftCorner: surface.bottomLeftRadius
                tint: Theme.colors.shadow
            }
        }

        contentItem: Item {
            id: holder
            readonly property real checkedProgress: root._clampedProgress
            readonly property color contentColor: root._currentIconColor
            readonly property real iconSize: root._currentIconSize
            onChildrenChanged: root._styleChildren()
        }
    }
}
