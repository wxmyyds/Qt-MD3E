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
    property real buttonSize: ToggleButtonDefaults.size
    property Component icon: null
    property ToggleButtonShapes shapes: ToggleButtonDefaults.shapesFor(buttonSize)
    property ToggleButtonColors colors: ToggleButtonDefaults.colors()
    property ToggleButtonElevation elevation: ToggleButtonDefaults.elevation()
    property var border: null
    property var contentPadding: ToggleButtonDefaults.contentPaddingFor(buttonSize, icon !== null)
    property QtObject interactionSource: null
    default property alias content: row.data

    readonly property alias hovered: input.hovered
    readonly property alias background: input.background
    readonly property alias down: input.down
    readonly property alias visualFocus: input.visualFocus
    readonly property bool mirrored: LayoutMirroring.enabled

    readonly property QtObject _defaultFont: ToggleButtonDefaults.textStyleFor(buttonSize)
    readonly property real _defaultIconSize: ToggleButtonDefaults.iconSizeFor(buttonSize)
    readonly property real _padStart: contentPadding?.start ?? 0
    readonly property real _padEnd: contentPadding?.end ?? 0
    readonly property real _padTop: contentPadding?.top ?? 0
    readonly property real _padBottom: contentPadding?.bottom ?? 0
    readonly property color _resolvedContentColor: !enabled ? colors.disabledContentColor
        : checked ? colors.checkedContentColor : colors.contentColor
    readonly property color _resolvedContainerColor: !enabled ? colors.disabledContainerColor
        : checked ? colors.checkedContainerColor : colors.containerColor
    readonly property var _targetShape: enabled && input.down ? shapes.pressedShape
        : checked ? shapes.checkedShape : shapes.shape
    readonly property real _targetElevation: elevation && !surface.parentGroup
        ? elevation.resolve(enabled, input.hovered, input.visualFocus, input.down) : 0
    readonly property real _containerHeight: Math.max(buttonSize, body.implicitHeight + _padTop + _padBottom)

    implicitHeight: Math.max(Appearance.button.minimumTarget, _containerHeight)
    implicitWidth: Math.max(Appearance.button.minimumTarget, body.implicitWidth + _padStart + _padEnd)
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

    function _styleItem(child) {
        if (!child || child instanceof Repeater) return;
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
            _styleItem(child);
        }
    }

    T.AbstractButton {
        id: input
        objectName: "toggleButtonInput"
        anchors.fill: parent
        focus: true
        enabled: root.enabled && root.visible
        topInset: Math.max(0, (height - root._containerHeight) / 2)
        bottomInset: topInset
        leftInset: 0
        rightInset: 0
        padding: 0
        checkable: false
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        Accessible.role: Accessible.CheckBox
        Accessible.checkable: true
        Accessible.checked: root.checked
        Accessible.name: root.Accessible.name || root._inferredAccessibleName
        Keys.forwardTo: [surface]

        onClicked: if (typeof root.onCheckedChange === "function") root.onCheckedChange(!root.checked)

        PointHandler { onActiveChanged: if (active) input.focusReason = Qt.MouseFocusReason }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        Binding { target: root.interactionSource; when: !!target; property: "hovered"; value: root.enabled && input.hovered }
        Binding { target: root.interactionSource; when: !!target; property: "focused"; value: root.enabled && input.visualFocus }
        Binding { target: root.interactionSource; when: !!target; property: "pressed"; value: root.enabled && input.down }

        background: ButtonSurface {
            id: surface
            objectName: "toggleButtonSurface"
            readonly property Item parentGroup: root.parent && "_isButtonGroup" in root.parent ? root.parent : null
            control: input
            tokens: Appearance.button
            stateLayerColor: root._resolvedContentColor
            rippleColor: root._resolvedContentColor
            targetShape: root._targetShape
            shapeMotion: Appearance.animation.expressiveFastSpatial
            color: root._resolvedContainerColor
            border.width: root.border ? (root.border.width ?? 0) : 0
            border.color: root.border ? (root.border.color ?? "transparent") : "transparent"

            Behavior on border.width {
                enabled: surface._ready
                NumberAnimation {
                    duration: Appearance.animation.expressiveFastSpatial.duration
                    easing.type: Appearance.animation.expressiveFastSpatial.type
                    easing.bezierCurve: Appearance.animation.expressiveFastSpatial.bezierCurve
                }
            }
            Behavior on border.color {
                enabled: surface._ready
                ColorAnimation {
                    duration: Appearance.animation.expressiveEffects.duration
                    easing.type: Appearance.animation.expressiveEffects.type
                    easing.bezierCurve: Appearance.animation.expressiveEffects.bezierCurve
                }
            }

            SurfaceShadow {
                objectName: "toggleButtonShadow"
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
            implicitWidth: body.implicitWidth
            implicitHeight: body.implicitHeight

            RowLayout {
                id: body
                spacing: ToggleButtonDefaults.iconSpacingFor(root.buttonSize)
                x: input.mirrored
                    ? root._padEnd + Math.max(0, (parent.width - root._padStart - root._padEnd - width) / 2)
                    : root._padStart + Math.max(0, (parent.width - root._padStart - root._padEnd - width) / 2)
                anchors.verticalCenter: parent.verticalCenter

                Loader {
                    id: iconSlot
                    visible: active
                    active: root.icon !== null
                    sourceComponent: root.icon
                    Layout.alignment: Qt.AlignVCenter
                    readonly property color contentColor: root._resolvedContentColor
                    readonly property real iconSize: root._defaultIconSize
                    onLoaded: root._styleItem(item)
                }

                RowLayout {
                    id: row
                    readonly property color contentColor: root._resolvedContentColor
                    readonly property real iconSize: root._defaultIconSize
                    spacing: ToggleButtonDefaults.iconSpacingFor(root.buttonSize)
                    Layout.alignment: Qt.AlignVCenter
                    onChildrenChanged: root._styleChildren()
                }
            }
        }
    }
    Component.onCompleted: _styleChildren()
}
