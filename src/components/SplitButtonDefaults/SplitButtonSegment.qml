pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Icons
import MD3E.Theme

FocusScope {
    id: root

    property var onClick: null
    property bool checked: false
    property var onCheckedChange: null
    property bool _isTrailing: false
    property real minContainerHeight: SplitButtonDefaults.smallContainerHeight
    property SplitButtonShapes shapes: _isTrailing
        ? SplitButtonDefaults.trailingButtonShapesFor(minContainerHeight)
        : SplitButtonDefaults.leadingButtonShapesFor(minContainerHeight)
    property ButtonColors colors: ButtonDefaults.buttonColors()
    property ButtonElevation elevation: ButtonDefaults.buttonElevation()
    property var border: null
    property var contentPadding: _isTrailing
        ? SplitButtonDefaults.trailingButtonContentPaddingFor(minContainerHeight)
        : SplitButtonDefaults.leadingButtonContentPaddingFor(minContainerHeight)
    property QtObject interactionSource: null
    default property alias content: row.data

    readonly property alias hovered: input.hovered
    readonly property alias background: input.background
    readonly property alias down: input.down
    readonly property alias visualFocus: input.visualFocus

    readonly property bool _toggleMode: typeof onCheckedChange === "function"
    readonly property QtObject _defaultFont: ButtonDefaults.textStyleFor(minContainerHeight)
    readonly property real _defaultIconSize: _isTrailing
        ? SplitButtonDefaults.trailingButtonIconSizeFor(minContainerHeight)
        : SplitButtonDefaults.leadingButtonIconSizeFor(minContainerHeight)
    readonly property real _padStart: contentPadding?.start ?? 0
    readonly property real _padEnd: contentPadding?.end ?? 0
    readonly property real _padTop: contentPadding?.top ?? 0
    readonly property real _padBottom: contentPadding?.bottom ?? 0
    readonly property color _resolvedContentColor: enabled ? colors.contentColor : colors.disabledContentColor
    readonly property color _resolvedContainerColor: enabled ? colors.containerColor : colors.disabledContainerColor
    readonly property var _targetShape: {
        if (enabled && input.down && shapes.pressedShape !== null && shapes.pressedShape !== undefined)
            return shapes.pressedShape;
        if (_toggleMode && checked && shapes.checkedShape !== null && shapes.checkedShape !== undefined)
            return shapes.checkedShape;
        return shapes.shape;
    }
    readonly property real _targetElevation: elevation
        ? elevation.resolve(enabled, input.hovered, input.visualFocus, input.down) : 0
    readonly property real _containerHeight: Math.max(minContainerHeight, row.implicitHeight + _padTop + _padBottom)
    readonly property real _minWidth: _isTrailing
        ? SplitButtonDefaults.trailingButtonWidthFor(minContainerHeight)
        : Appearance.button.minimumTarget

    readonly property real _opticalShift: {
        if (!_isTrailing) return 0;
        const avgLeft = (surface.topLeftRadius + surface.bottomLeftRadius) / 2;
        const avgRight = (surface.topRightRadius + surface.bottomRightRadius) / 2;
        return 0.11 * (avgLeft - avgRight);
    }

    implicitHeight: Math.max(Appearance.button.minimumTarget, _containerHeight)
    implicitWidth: Math.max(Appearance.button.minimumTarget, _minWidth, row.implicitWidth + _padStart + _padEnd)
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Accessible.ignored: true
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

    T.AbstractButton {
        id: input
        objectName: root._isTrailing ? "splitTrailingInput" : "splitLeadingInput"
        anchors.fill: parent
        focus: true
        enabled: root.enabled && root.visible
        topInset: Math.max(0, (height - root._containerHeight) / 2)
        bottomInset: topInset
        padding: 0
        checkable: false
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        Accessible.role: root._toggleMode ? Accessible.CheckBox : Accessible.Button
        Accessible.checkable: root._toggleMode
        Accessible.checked: root._toggleMode && root.checked
        Accessible.name: root.Accessible.name || root._inferredAccessibleName
        Keys.forwardTo: [surface]

        onClicked: {
            if (root._toggleMode) root.onCheckedChange(!root.checked);
            else if (typeof root.onClick === "function") root.onClick();
        }

        PointHandler { onActiveChanged: if (active) input.focusReason = Qt.MouseFocusReason }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        Binding { target: root.interactionSource; property: "hovered"; value: root.enabled && input.hovered }
        Binding { target: root.interactionSource; property: "focused"; value: root.enabled && input.visualFocus }
        Binding { target: root.interactionSource; property: "pressed"; value: root.enabled && input.down }

        background: ButtonSurface {
            id: surface
            objectName: root._isTrailing ? "splitTrailingSurface" : "splitLeadingSurface"
            control: input
            tokens: Appearance.button
            stateLayerColor: root._resolvedContentColor
            rippleColor: root._resolvedContentColor
            targetShape: root._targetShape
            shapeMotion: Appearance.animation.expressiveEffects
            color: root._resolvedContainerColor
            border.width: root.border ? (root.border.width ?? 0) : 0
            border.color: root.border ? (root.border.color ?? "transparent") : "transparent"

            Rectangle {
                objectName: surface.objectName + "ActiveOverlay"
                anchors.fill: parent
                visible: root._isTrailing && root._toggleMode && root.checked && root.enabled
                opacity: 0.10
                color: root._resolvedContentColor
                topLeftRadius: surface.topLeftRadius
                topRightRadius: surface.topRightRadius
                bottomRightRadius: surface.bottomRightRadius
                bottomLeftRadius: surface.bottomLeftRadius
                Accessible.ignored: true
            }

            SurfaceShadow {
                objectName: root._isTrailing ? "splitTrailingShadow" : "splitLeadingShadow"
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
                spacing: ButtonDefaults.iconSpacingFor(root.minContainerHeight)
                x: (input.mirrored
                    ? root._padEnd + Math.max(0, (parent.width - root._padStart - root._padEnd - width) / 2)
                    : root._padStart + Math.max(0, (parent.width - root._padStart - root._padEnd - width) / 2))
                    + root._opticalShift
                anchors.verticalCenter: parent.verticalCenter
                onChildrenChanged: root._styleChildren()
            }
        }
    }
    Component.onCompleted: _styleChildren()
}
