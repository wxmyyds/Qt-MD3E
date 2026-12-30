pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Icons
import MD3E.Theme

FocusScope {
    id: root

    property var onClick: null
    property var shape: CardDefaults.shape
    property CardColors colors: CardDefaults.cardColors()
    property CardElevation elevation: CardDefaults.cardElevation()
    property var _border: null
    property QtObject interactionSource: null
    default property alias content: column.data

    readonly property bool _interactive: typeof onClick === "function"
    readonly property bool _hovered: enabled && visible && (_interactive ? input.hovered : !!interactionSource?.hovered)
    readonly property bool _focused: enabled && visible && (_interactive ? input.visualFocus : !!interactionSource?.focused)
    readonly property bool _pressed: enabled && visible && (_interactive ? input.down : !!interactionSource?.pressed)
    readonly property bool _dragged: enabled && visible && !!interactionSource?.dragged
    readonly property color _resolvedContainerColor: enabled ? colors.containerColor : colors.disabledContainerColor
    readonly property color _resolvedContentColor: enabled ? colors.contentColor : colors.disabledContentColor
    readonly property real _targetElevation: elevation
        ? elevation.resolve(_interactive || interactionSource !== null, enabled, _hovered, _focused, _pressed, _dragged) : 0
    readonly property bool _rtl: LayoutMirroring.enabled

    function _corner(spec, key, fallbackKey) {
        const limit = Math.min(width, height) / 2;
        if (typeof spec === "number")
            return Math.max(0, Math.min(spec >= 9000 ? limit : spec, limit));
        if (spec && typeof spec === "object") {
            let v = spec[key];
            if (v === undefined && fallbackKey) v = spec[fallbackKey];
            if (v === undefined) v = spec.radius ?? 0;
            return Math.max(0, Math.min(v >= 9000 ? limit : v, limit));
        }
        return 0;
    }

    implicitWidth: Math.max(_interactive ? Appearance.card.minimumTarget : 0, column.implicitWidth)
    implicitHeight: Math.max(_interactive ? Appearance.card.minimumTarget : 0, column.implicitHeight)
    Layout.minimumWidth: _interactive ? Appearance.card.minimumTarget : 0
    Layout.minimumHeight: _interactive ? Appearance.card.minimumTarget : 0
    Accessible.ignored: _interactive
    Accessible.role: Accessible.Grouping
    LayoutMirroring.childrenInherit: true

    property var _styledItems: []

    function _styleTree(node) {
        if (!node || _styledItems.includes(node)) return;
        _styledItems.push(node);
        if (node instanceof MaterialSymbol || node instanceof Text) {
            if (Qt.colorEqual(node.color, "#000000"))
                node.color = Qt.binding(() => root._resolvedContentColor);
        }
        if ("children" in node && node.children) {
            for (let i = 0; i < node.children.length; ++i)
                _styleTree(node.children[i]);
        }
    }

    function _inferredLabel(node) {
        if (!node) return "";
        if (node instanceof Text && !(node instanceof MaterialSymbol) && node.text)
            return node.text;
        if ("children" in node && node.children) {
            for (let i = 0; i < node.children.length; ++i) {
                const s = _inferredLabel(node.children[i]);
                if (s) return s;
            }
        }
        return "";
    }

    Rectangle {
        id: surface
        objectName: "cardSurface"
        anchors.fill: parent
        color: root._resolvedContainerColor
        // Qt 6.8 software occlusion checks radius, not the individual corners.
        radius: Math.max(topLeftRadius, topRightRadius, bottomLeftRadius, bottomRightRadius)
        topLeftRadius: root._corner(root.shape, root._rtl ? "topEnd" : "topStart", "topLeft")
        topRightRadius: root._corner(root.shape, root._rtl ? "topStart" : "topEnd", "topRight")
        bottomRightRadius: root._corner(root.shape, root._rtl ? "bottomStart" : "bottomEnd", "bottomRight")
        bottomLeftRadius: root._corner(root.shape, root._rtl ? "bottomEnd" : "bottomStart", "bottomLeft")
        border.width: root._border ? (root._border.width ?? 0) : 0
        border.color: root._border ? (root._border.color ?? "transparent") : "transparent"

        SurfaceShadow {
            objectName: "cardShadow"
            targetElevation: root._targetElevation
            topLeftCorner: surface.topLeftRadius
            topRightCorner: surface.topRightRadius
            bottomRightCorner: surface.bottomRightRadius
            bottomLeftCorner: surface.bottomLeftRadius
            snapWhenDisabled: !root.enabled
            tint: Theme.colors.shadow
        }

        StateLayer {
            objectName: "cardStateLayer"
            anchors.fill: parent
            visible: root._interactive || root.interactionSource !== null
            enabled: root.enabled
            topLeftRadius: surface.topLeftRadius
            topRightRadius: surface.topRightRadius
            bottomRightRadius: surface.bottomRightRadius
            bottomLeftRadius: surface.bottomLeftRadius
            hovered: root._hovered
            focused: root._focused
            dragged: root._dragged
            color: root._resolvedContentColor
        }

        RippleEffect {
            id: ripple
            objectName: "cardRipple"
            anchors.fill: parent
            enabled: root._interactive && root.enabled && root.visible
            color: root._resolvedContentColor
            topLeftRadius: surface.topLeftRadius
            topRightRadius: surface.topRightRadius
            bottomRightRadius: surface.bottomRightRadius
            bottomLeftRadius: surface.bottomLeftRadius
        }
    }

    T.AbstractButton {
        id: input
        objectName: "cardInput"
        anchors.fill: parent
        visible: root._interactive
        enabled: root._interactive && root.enabled && root.visible
        focus: enabled
        focusPolicy: root._interactive ? Qt.StrongFocus : Qt.NoFocus
        hoverEnabled: root._interactive
        Accessible.ignored: !root._interactive
        Accessible.role: Accessible.Button
        Accessible.name: root.Accessible.name || root._inferredLabel(column)
        Accessible.description: root.Accessible.description
        HoverHandler { enabled: root._interactive; cursorShape: Qt.PointingHandCursor }
        PointHandler {
            enabled: root._interactive
            onActiveChanged: if (active) input.focusReason = Qt.MouseFocusReason
        }
        onClicked: if (root._interactive) root.onClick()
        onPressed: ripple.startAt(pressX, pressY)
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

    Binding { target: root.interactionSource; when: root._interactive; property: "hovered"; value: root._hovered }
    Binding { target: root.interactionSource; when: root._interactive; property: "focused"; value: root._focused }
    Binding { target: root.interactionSource; when: root._interactive; property: "pressed"; value: root._pressed }

    ColumnLayout {
        id: column
        anchors.fill: parent
        spacing: 0
        readonly property color contentColor: root._resolvedContentColor
        onChildrenChanged: root._styleTree(column)
    }
    Component.onCompleted: _styleTree(column)

    Rectangle {
        objectName: "cardFocusRing"
        visible: root._interactive && root.enabled && input.visualFocus
        anchors.fill: surface
        // Rectangle draws the stroke inside its bounds. A clipped card needs
        // the whole ring inside the surface, without shrinking the hit target.
        anchors.margins: root.clip ? Appearance.card.focusOffset
                                   : -(Appearance.card.focusOffset + Appearance.card.focusThickness)
        color: "transparent"
        topLeftRadius: Math.max(0, surface.topLeftRadius - anchors.margins)
        topRightRadius: Math.max(0, surface.topRightRadius - anchors.margins)
        bottomRightRadius: Math.max(0, surface.bottomRightRadius - anchors.margins)
        bottomLeftRadius: Math.max(0, surface.bottomLeftRadius - anchors.margins)
        border.width: Appearance.card.focusThickness
        border.color: Theme.colors.secondary
        antialiasing: true
        Accessible.ignored: true
    }
}
