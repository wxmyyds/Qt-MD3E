pragma Singleton
import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root

    readonly property real minWidth: Appearance.button.minimumTarget
    readonly property real minHeight: ToggleButtonSize.small
    readonly property real size: ToggleButtonSize.small
    readonly property real iconSize: ButtonDefaults.smallIconSize
    readonly property real iconSpacing: ButtonDefaults.iconSpacing

    readonly property Component _colorsFactory: Component { ToggleButtonColors {} }
    readonly property Component _shapesFactory: Component { ToggleButtonShapes {} }

    function shapes(overrides = {}) {
        return _shapesFactory.createObject(null, overrides);
    }
    function shapesFor(buttonSize = size) {
        const key = ButtonDefaults._keyForHeight(buttonSize);
        const s = Appearance.button.sizes[key];
        return _shapesFactory.createObject(null, {
            shape: Appearance.shapes.full,
            pressedShape: s.pressed,
            checkedShape: s.square
        });
    }
    function squareShapesFor(buttonSize = size) {
        const key = ButtonDefaults._keyForHeight(buttonSize);
        const s = Appearance.button.sizes[key];
        return _shapesFactory.createObject(null, {
            shape: s.square,
            pressedShape: s.pressed,
            checkedShape: Appearance.shapes.full
        });
    }
    function contentPaddingFor(buttonSize = size, hasStartIcon = false, hasEndIcon = false) {
        return ButtonDefaults.contentPaddingFor(buttonSize, hasStartIcon, hasEndIcon);
    }
    function iconSizeFor(buttonSize = size) {
        return ButtonDefaults.iconSizeFor(buttonSize);
    }
    function iconSpacingFor(buttonSize = size) {
        return ButtonDefaults.iconSpacingFor(buttonSize);
    }
    function textStyleFor(buttonSize = size) {
        return ButtonDefaults.textStyleFor(buttonSize);
    }

    function colors(overrides = {}) {
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: Theme.colors.surfaceContainer,
            contentColor: Theme.colors.onSurfaceVariant,
            disabledContainerColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.button.disabledContainerOpacity),
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurfaceVariant, Appearance.button.disabledContentOpacity),
            checkedContainerColor: Theme.colors.primary,
            checkedContentColor: Theme.colors.onPrimary
        }, overrides));
    }
    readonly property Component _elevationFactory: Component { ToggleButtonElevation {} }
    function elevation(overrides = {}) {
        return _elevationFactory.createObject(null, overrides);
    }
}
