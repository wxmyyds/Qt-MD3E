pragma Singleton
import QtQuick
import MD3E.Icons
import MD3E.Theme

QtObject {
    id: root

    readonly property real expandedRatio: Appearance.buttonGroup.expandedRatio
    readonly property real betweenSpace: Appearance.buttonGroup.sizes.small.spacing
    readonly property real connectedSpaceBetween: Appearance.buttonGroup.connectedSpacing
    readonly property var horizontalArrangement: ({ spacing: Appearance.buttonGroup.sizes.small.spacing })
    readonly property var connectedSpaceBetweenArrangement: ({ spacing: Appearance.buttonGroup.connectedSpacing })

    readonly property var connectedLeadingButtonPressShape: _asym(Appearance.shapes.full, 4, 4, Appearance.shapes.full)
    readonly property var connectedMiddleButtonPressShape: 4
    readonly property var connectedTrailingButtonPressShape: _asym(4, Appearance.shapes.full, Appearance.shapes.full, 4)

    readonly property Component _toggleShapesFactory: Component { ToggleButtonShapes {} }

    function _asym(topStart, topEnd, bottomEnd, bottomStart) {
        return { topStart, topEnd, bottomEnd, bottomStart };
    }
    function _sizeToken(buttonSize = ToggleButtonSize.small) {
        const key = ButtonDefaults._keyForHeight(buttonSize);
        return Appearance.buttonGroup.sizes[key];
    }

    function connectedLeadingButtonShapes(overrides = {}) {
        const s = _sizeToken(overrides.buttonSize ?? ToggleButtonSize.small);
        return _toggleShapesFactory.createObject(null, {
            shape: overrides.shape ?? _asym(Appearance.shapes.full, s.inner, s.inner, Appearance.shapes.full),
            pressedShape: overrides.pressedShape ?? _asym(Appearance.shapes.full, s.pressed, s.pressed, Appearance.shapes.full),
            checkedShape: overrides.checkedShape ?? Appearance.shapes.full
        });
    }
    function connectedMiddleButtonShapes(overrides = {}) {
        const s = _sizeToken(overrides.buttonSize ?? ToggleButtonSize.small);
        return _toggleShapesFactory.createObject(null, {
            shape: overrides.shape ?? s.inner,
            pressedShape: overrides.pressedShape ?? s.pressed,
            checkedShape: overrides.checkedShape ?? Appearance.shapes.full
        });
    }
    function connectedTrailingButtonShapes(overrides = {}) {
        const s = _sizeToken(overrides.buttonSize ?? ToggleButtonSize.small);
        return _toggleShapesFactory.createObject(null, {
            shape: overrides.shape ?? _asym(s.inner, Appearance.shapes.full, Appearance.shapes.full, s.inner),
            pressedShape: overrides.pressedShape ?? _asym(s.pressed, Appearance.shapes.full, Appearance.shapes.full, s.pressed),
            checkedShape: overrides.checkedShape ?? Appearance.shapes.full
        });
    }
    function spacingFor(buttonSize = ToggleButtonSize.small) {
        return _sizeToken(buttonSize).spacing;
    }

    component OverflowIndicator: FilledIconButton {
        id: indicator
        required property ButtonGroupMenuState menuState
        objectName: "buttonGroupOverflow"
        Accessible.name: qsTr("更多操作")
        onClick: () => menuState.isExpanded ? menuState.dismiss() : menuState.show()
        MaterialSymbol { text: "more_vert" }
    }
}
