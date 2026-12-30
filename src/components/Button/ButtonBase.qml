pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Icons
import MD3E.Theme

T.AbstractButton {
    id: root

    required property var onClick
    property var shape: ButtonDefaults.shape
    property ButtonShapes shapes: null
    property ButtonColors colors: ButtonDefaults.buttonColors()
    property ButtonElevation elevation: ButtonDefaults.buttonElevation()
    property var border: null
    property var contentPadding: shapes ? ButtonDefaults.contentPaddingFor(_baseHeight) : ButtonDefaults.contentPadding
    property QtObject interactionSource: null
    property real minContainerWidth: Appearance.button.minWidth
    property real minContainerHeight: Appearance.button.minHeight
    property bool _useToolbarContentColor: false
    default property alias content: row.data

    readonly property real _baseHeight: minContainerHeight
    readonly property QtObject _defaultFont: shapes ? ButtonDefaults.textStyleFor(_baseHeight) : Typography.labelLarge
    readonly property real _defaultIconSize: shapes ? ButtonDefaults.iconSizeFor(_baseHeight) : ButtonDefaults.iconSize
    readonly property real _padStart: contentPadding?.start ?? 0
    readonly property real _padEnd: contentPadding?.end ?? 0
    readonly property real _padTop: contentPadding?.top ?? 0
    readonly property real _padBottom: contentPadding?.bottom ?? 0
    readonly property color _resolvedContentColor: {
        if (!enabled) return colors.disabledContentColor;
        if (_useToolbarContentColor) {
            const palette = surface.toolbarPaletteFor(parent);
            if (palette) return palette.contentColor;
        }
        return colors.contentColor;
    }
    readonly property color _resolvedContainerColor: enabled ? colors.containerColor : colors.disabledContainerColor
    readonly property var _targetShape: {
        if (shapes) return enabled && down ? shapes.pressedShape : shapes.shape;
        return shape;
    }
    readonly property real _targetElevation: elevation && !surface.parentGroup
        ? elevation.resolve(enabled, hovered, visualFocus, down) : 0
    readonly property real _containerHeight: Math.max(minContainerHeight, row.implicitHeight + _padTop + _padBottom)

    implicitHeight: Math.max(Appearance.button.minimumTarget, _containerHeight)
    implicitWidth: Math.max(Appearance.button.minimumTarget, minContainerWidth, row.implicitWidth + _padStart + _padEnd)
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    topInset: Math.max(0, (height - _containerHeight) / 2)
    bottomInset: topInset
    leftInset: 0
    rightInset: 0
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.Button
    Accessible.name: _inferredAccessibleName
    Keys.forwardTo: [surface]
    LayoutMirroring.childrenInherit: true

    property var _styledItems: []

    readonly property string _inferredAccessibleName: {
        for (let i = 0; i < row.children.length; ++i) {
            const c = row.children[i];
            if (c instanceof Text && !(c instanceof MaterialSymbol) && c.text)
                return c.text;
        }
        return "";
    }

    onClicked: if (typeof onClick === "function") onClick()

    PointHandler { onActiveChanged: if (active) root.focusReason = Qt.MouseFocusReason }
    HoverHandler { cursorShape: Qt.PointingHandCursor }
    Binding { target: root.interactionSource; property: "hovered"; value: root.enabled && root.hovered }
    Binding { target: root.interactionSource; property: "focused"; value: root.enabled && root.visualFocus }
    Binding { target: root.interactionSource; property: "pressed"; value: root.enabled && root.down }

    function _pruneStyledItems() {
        _styledItems = _styledItems.filter(item => Qt.isQtObject(item));
    }

    function _styleChildren() {
        if (_styledItems.length > row.children.length)
            Qt.callLater(_pruneStyledItems);
        for (let i = 0; i < row.children.length; ++i) {
            const child = row.children[i];
            if (!child || child instanceof Repeater || _styledItems.includes(child)) continue;
            _styledItems.push(child);
            child.Accessible.ignored = true;
            if (child instanceof MaterialSymbol) {
                if (Qt.colorEqual(child.color, "#000000"))
                    child.color = Qt.binding(() => root._resolvedContentColor);
                if (child.iconSize === 22) {
                    child.iconSize = Qt.binding(() => root._defaultIconSize);
                    child.Layout.preferredWidth = Qt.binding(() => root._defaultIconSize);
                    child.Layout.preferredHeight = Qt.binding(() => root._defaultIconSize);
                }
            } else if (child instanceof Text) {
                if (Qt.colorEqual(child.color, "#000000"))
                    child.color = Qt.binding(() => root._resolvedContentColor);
                if (child.font.family !== Fonts.ui) {
                    child.font.family = Qt.binding(() => root._defaultFont.family);
                    child.font.pixelSize = Qt.binding(() => root._defaultFont.pixelSize);
                    child.font.weight = Qt.binding(() => root._defaultFont.weight);
                    child.font.letterSpacing = Qt.binding(() => root._defaultFont.letterSpacing);
                    child.lineHeightMode = Text.FixedHeight;
                    child.lineHeight = Qt.binding(() => root._defaultFont.lineHeight);
                    child.verticalAlignment = Text.AlignVCenter;
                    child.Layout.preferredHeight = Qt.binding(() => child.lineCount > 1 ? child.implicitHeight : root._defaultFont.lineHeight);
                }
            }
        }
    }

    background: ButtonSurface {
        id: surface
        objectName: "buttonSurface"
        readonly property Item parentGroup: root.parent && "_isButtonGroup" in root.parent ? root.parent : null
        control: root
        tokens: Appearance.button
        stateLayerColor: root._resolvedContentColor
        rippleColor: root._resolvedContentColor
        targetShape: root._targetShape
        shapeMotion: Appearance.animation.expressiveEffects
        color: root._resolvedContainerColor
        border.width: root.border ? (root.border.width ?? 0) : 0
        border.color: root.border ? (root.border.color ?? "transparent") : "transparent"

        SurfaceShadow {
            objectName: "buttonShadow"
            targetElevation: root._targetElevation
            topLeftCorner: surface.topLeftRadius
            topRightCorner: surface.topRightRadius
            bottomRightCorner: surface.bottomRightRadius
            bottomLeftCorner: surface.bottomLeftRadius
            snapWhenDisabled: !root.enabled
            tint: Theme.colors.shadow
        }
    }

    contentItem: Item {
        implicitWidth: row.implicitWidth
        implicitHeight: row.implicitHeight

        RowLayout {
            id: row
            readonly property color contentColor: root._resolvedContentColor
            readonly property real iconSize: root._defaultIconSize
            spacing: root.shapes ? ButtonDefaults.iconSpacingFor(root._baseHeight) : ButtonDefaults.iconSpacing
            x: root.mirrored
                ? root._padEnd + Math.max(0, (parent.width - root._padStart - root._padEnd - width) / 2)
                : root._padStart + Math.max(0, (parent.width - root._padStart - root._padEnd - width) / 2)
            anchors.verticalCenter: parent.verticalCenter
            onChildrenChanged: root._styleChildren()
        }
    }
    Component.onCompleted: _styleChildren()
}
