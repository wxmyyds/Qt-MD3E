pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Icons
import MD3E.Theme

FocusScope {
    id: root

    required property var onClick
    property Component text: null
    property Component icon: null
    property bool expanded: true
    property var shape: FloatingActionButtonDefaults.smallExtendedFabShape
    property color containerColor: FloatingActionButtonDefaults.containerColor
    property color contentColor: FloatingActionButtonDefaults.contentColorFor(containerColor)
    property FloatingActionButtonElevation elevation: FloatingActionButtonDefaults.elevation()
    property QtObject interactionSource: null
    required property var _token
    default property alias content: customRow.data

    readonly property alias hovered: input.hovered
    readonly property alias down: input.down
    readonly property alias visualFocus: input.visualFocus

    readonly property bool _slotMode: text !== null || icon !== null
    readonly property bool _hasIcon: icon !== null
    readonly property bool _effectiveExpanded: !_slotMode || !_hasIcon || expanded
    readonly property real _height: _token.height
    readonly property real _minExpandedWidth: _token.minWidth ?? _token.height
    readonly property real _startPad: _token.startPadding ?? _token.padding
    readonly property real _endPad: _token.endPadding ?? _token.padding
    readonly property real _textOnlyPad: _token.textPadding ?? _token.padding
    readonly property real _gap: _token.gap
    readonly property real _iconSize: _token.icon
    readonly property QtObject _font: _token.font
    readonly property real _targetElevation: elevation
        ? elevation.resolve(input.hovered, input.visualFocus, input.down) : 0

    property real _expansion: _effectiveExpanded ? 1 : 0
    property bool _ready: false
    Component.onCompleted: {
        _styleChildren();
        _ready = true;
    }
    Behavior on _expansion {
        enabled: root._ready
        NumberAnimation {
            duration: Appearance.animation.expressiveFastSpatial.duration
            easing.type: Appearance.animation.expressiveFastSpatial.type
            easing.bezierCurve: Appearance.animation.expressiveFastSpatial.bezierCurve
        }
    }
    readonly property real _progress: _slotMode && _hasIcon ? Math.max(0, _expansion) : 1
    readonly property real _fullSlotWidth: {
        const tw = textSlot.item ? textSlot.item.implicitWidth : 0;
        if (_hasIcon) return Math.max(_minExpandedWidth, _startPad + _iconSize + _gap + tw + _endPad);
        return Math.max(_minExpandedWidth, 2 * _textOnlyPad + tw);
    }
    readonly property real _customFullWidth: Math.max(_minExpandedWidth, 2 * _textOnlyPad + customRow.implicitWidth)

    implicitHeight: _height
    implicitWidth: _slotMode
        ? (_height + (_fullSlotWidth - _height) * _progress)
        : _customFullWidth
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Accessible.ignored: true
    LayoutMirroring.childrenInherit: true

    property var _styledItems: []

    readonly property string _inferredAccessibleName: {
        if (textSlot.item instanceof Text) return textSlot.item.text;
        for (let i = 0; i < customRow.children.length; ++i) {
            const c = customRow.children[i];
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
                child.color = Qt.binding(() => root.contentColor);
            if (child.iconSize === 22)
                child.iconSize = Qt.binding(() => root._iconSize);
        } else if (child instanceof Text) {
            if (Qt.colorEqual(child.color, "#000000"))
                child.color = Qt.binding(() => root.contentColor);
            if (child.font.family !== Fonts.ui) {
                child.font.family = Qt.binding(() => root._font.family);
                child.font.pixelSize = Qt.binding(() => root._font.pixelSize);
                child.font.weight = Qt.binding(() => root._font.weight);
                child.font.letterSpacing = Qt.binding(() => root._font.letterSpacing);
            }
        }
    }

    function _pruneStyledItems() {
        _styledItems = _styledItems.filter(item => Qt.isQtObject(item));
    }

    function _styleChildren() {
        if (_styledItems.length > customRow.children.length)
            Qt.callLater(_pruneStyledItems);
        for (let i = 0; i < customRow.children.length; ++i) {
            const child = customRow.children[i];
            if (!child || child instanceof Repeater || _styledItems.includes(child)) continue;
            _styledItems.push(child);
            _styleItem(child);
        }
    }

    T.AbstractButton {
        id: input
        objectName: "extendedFabInput"
        anchors.fill: parent
        focus: true
        enabled: root.enabled && root.visible
        padding: 0
        checkable: false
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        Accessible.role: Accessible.Button
        Accessible.name: root.Accessible.name || root._inferredAccessibleName
        Keys.forwardTo: [surface]

        onClicked: if (typeof root.onClick === "function") root.onClick()

        PointHandler { onActiveChanged: if (active) input.focusReason = Qt.MouseFocusReason }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        Binding { target: root.interactionSource; when: !!target; property: "hovered"; value: input.hovered }
        Binding { target: root.interactionSource; when: !!target; property: "focused"; value: input.visualFocus }
        Binding { target: root.interactionSource; when: !!target; property: "pressed"; value: input.down }

        background: ButtonSurface {
            id: surface
            objectName: "extendedFabSurface"
            control: input
            tokens: Appearance.fab
            stateLayerColor: root.contentColor
            rippleColor: root.contentColor
            targetShape: root.shape
            animateSurface: false
            color: root.containerColor

            SurfaceShadow {
                objectName: "extendedFabShadow"
                targetElevation: root._targetElevation
                topLeftCorner: surface.topLeftRadius
                topRightCorner: surface.topRightRadius
                bottomRightCorner: surface.bottomRightRadius
                bottomLeftCorner: surface.bottomLeftRadius
                tint: Theme.colors.shadow
            }
        }

        contentItem: Item {
            id: contents
            readonly property real collapsedIconX: (width - root._iconSize) / 2
            readonly property real iconLeading: collapsedIconX + (root._startPad - collapsedIconX) * root._progress

            Loader {
                id: iconSlot
                visible: root._slotMode && root._hasIcon
                active: root._slotMode && root._hasIcon
                sourceComponent: root.icon
                width: root._iconSize
                height: root._iconSize
                x: input.mirrored ? parent.width - contents.iconLeading - width : contents.iconLeading
                anchors.verticalCenter: parent.verticalCenter
                readonly property color contentColor: root.contentColor
                readonly property real iconSize: root._iconSize
                onLoaded: {
                    if (item) item.anchors.centerIn = iconSlot;
                    root._styleItem(item);
                }
            }

            Item {
                readonly property real start: root._hasIcon ? contents.iconLeading + root._iconSize + root._gap : root._textOnlyPad
                readonly property real end: root._hasIcon ? root._endPad : root._textOnlyPad
                x: input.mirrored ? end : start
                width: Math.max(0, parent.width - start - end)
                height: parent.height
                clip: true
                opacity: root._effectiveExpanded ? 1 : 0
                visible: root._slotMode && opacity > 0 && width > 0
                Behavior on opacity {
                    enabled: root._ready
                    NumberAnimation {
                        duration: Appearance.animation.expressiveFastEffects.duration
                        easing.type: Appearance.animation.expressiveFastEffects.type
                        easing.bezierCurve: Appearance.animation.expressiveFastEffects.bezierCurve
                    }
                }

                Loader {
                    id: textSlot
                    active: root._slotMode && root.text !== null
                    sourceComponent: root.text
                    x: !root._hasIcon ? (parent.width - width) / 2 : input.mirrored ? parent.width - width : 0
                    anchors.verticalCenter: parent.verticalCenter
                    readonly property color contentColor: root.contentColor
                    onLoaded: root._styleItem(item)
                }
            }

            RowLayout {
                id: customRow
                visible: !root._slotMode
                spacing: root._gap
                anchors.centerIn: parent
                readonly property color contentColor: root.contentColor
                readonly property real iconSize: root._iconSize
                onChildrenChanged: root._styleChildren()
            }
        }
    }
}
