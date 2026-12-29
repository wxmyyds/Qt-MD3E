import QtQuick
import QtQuick.Templates as T
import MD3E.Theme
import MD3E.Color
import MD3E.Icons

T.AbstractButton {
    id: root
    required property var onClick
    required property Component content
    property real shape: _spec.fabRadius + (1 - _progress) * (_spec.mediumFabRadius - _spec.fabRadius)
    property color containerColor: _vibrant ? _spec.vibrantFabContainerColor : _spec.standardFabContainerColor
    property color contentColor: _vibrant ? _spec.vibrantFabContentColor : _spec.standardFabContentColor
    property QtObject interactionSource: null
    property bool _vibrant: false
    readonly property QtObject _spec: Appearance.toolbar
    readonly property real _progress: parent && "_toolbarFabProgress" in parent ? parent._toolbarFabProgress : 1
    readonly property real _side: _spec.fabSize + (1 - _progress) * (_spec.mediumFabSize - _spec.fabSize)
    readonly property real _iconSize: _spec.fabIcon + (1 - _progress) * (_spec.mediumFabIcon - _spec.fabIcon)
    readonly property color _ink: enabled ? contentColor : ColorScheme.applyAlpha(_spec.disabledColor, _spec.disabledOpacity)
    readonly property real _elevation: !enabled ? 0 : hovered && !down && !visualFocus
        ? _spec.fabHoverElevation + (1 - _progress) * (_spec.mediumFabHoverElevation - _spec.fabHoverElevation)
        : _spec.fabElevation + (1 - _progress) * (_spec.mediumFabElevation - _spec.fabElevation)
    implicitWidth: _side
    implicitHeight: _side
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.Button
    onClicked: if (typeof onClick === "function") onClick()
    Keys.forwardTo: [surface]
    PointHandler { onActiveChanged: if (active) root.focusReason = Qt.MouseFocusReason }
    HoverHandler { cursorShape: Qt.PointingHandCursor }
    Binding { target: root.interactionSource; property: "hovered"; when: !!root.interactionSource; value: root.hovered }
    Binding { target: root.interactionSource; property: "focused"; when: !!root.interactionSource; value: root.visualFocus }
    Binding { target: root.interactionSource; property: "pressed"; when: !!root.interactionSource; value: root.down }
    background: ButtonSurface {
        id: surface
        objectName: "toolbarFabSurface"
        control: root
        valid: true
        tokens: root._spec
        targetShape: root.shape
        animateSurface: false
        focusIndicatorColor: root._spec.focusColor
        stateLayerColor: root._ink
        rippleColor: root._ink
        color: root.enabled ? root.containerColor : ColorScheme.applyAlpha(root._spec.disabledColor, root._spec.disabledContainerOpacity)
        SurfaceShadow {
            objectName: "toolbarFabShadow"
            targetElevation: root._elevation
            leftCorner: surface.topLeftRadius
            tint: root._spec.shadowColor
        }
    }
    contentItem: Loader {
        sourceComponent: root.content
        readonly property color contentColor: root._ink
        readonly property real iconSize: root._iconSize
        onLoaded: {
            const symbol = item as MaterialSymbol;
            if (symbol) {
                symbol.color = Qt.binding(() => root._ink);
                symbol.iconSize = Qt.binding(() => root._iconSize);
            }
            const visual = item as Item;
            if (visual) visual.Accessible.ignored = true;
        }
    }
}
