pragma Singleton
import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root

    readonly property real minWidth: Appearance.button.minWidth
    readonly property real minHeight: Appearance.button.minHeight
    readonly property real extraSmallContainerHeight: Appearance.button.sizes.extraSmall.height
    readonly property real mediumContainerHeight: Appearance.button.sizes.medium.height
    readonly property real largeContainerHeight: Appearance.button.sizes.large.height
    readonly property real extraLargeContainerHeight: Appearance.button.sizes.extraLarge.height

    readonly property real iconSize: Appearance.button.classicIconSize
    readonly property real extraSmallIconSize: Appearance.button.sizes.extraSmall.icon
    readonly property real smallIconSize: Appearance.button.sizes.small.icon
    readonly property real mediumIconSize: Appearance.button.sizes.medium.icon
    readonly property real largeIconSize: Appearance.button.sizes.large.icon
    readonly property real extraLargeIconSize: Appearance.button.sizes.extraLarge.icon

    readonly property real extraSmallIconSpacing: Appearance.button.sizes.extraSmall.gap
    readonly property real iconSpacing: Appearance.button.sizes.small.gap
    readonly property real mediumIconSpacing: Appearance.button.sizes.medium.gap
    readonly property real largeIconSpacing: Appearance.button.sizes.large.gap
    readonly property real extraLargeIconSpacing: Appearance.button.sizes.extraLarge.gap

    readonly property real shape: Appearance.shapes.full
    readonly property real elevatedShape: Appearance.shapes.full
    readonly property real filledTonalShape: Appearance.shapes.full
    readonly property real outlinedShape: Appearance.shapes.full
    readonly property real textShape: Appearance.shapes.full
    readonly property real squareShape: Appearance.button.sizes.small.square
    readonly property real extraSmallPressedShape: Appearance.button.sizes.extraSmall.pressed
    readonly property real pressedShape: Appearance.button.sizes.small.pressed
    readonly property real mediumPressedShape: Appearance.button.sizes.medium.pressed
    readonly property real largePressedShape: Appearance.button.sizes.large.pressed
    readonly property real extraLargePressedShape: Appearance.button.sizes.extraLarge.pressed

    readonly property var contentPadding: ({
        start: Appearance.button.classicHorizontalPadding,
        top: Appearance.button.classicVerticalPadding,
        end: Appearance.button.classicHorizontalPadding,
        bottom: Appearance.button.classicVerticalPadding
    })
    readonly property var buttonWithIconContentPadding: ({
        start: Appearance.button.classicWithIconStartPadding,
        top: Appearance.button.classicVerticalPadding,
        end: Appearance.button.classicHorizontalPadding,
        bottom: Appearance.button.classicVerticalPadding
    })
    readonly property var textButtonContentPadding: ({
        start: Appearance.button.textButtonHorizontalPadding,
        top: Appearance.button.classicVerticalPadding,
        end: Appearance.button.textButtonHorizontalPadding,
        bottom: Appearance.button.classicVerticalPadding
    })
    readonly property var textButtonWithIconContentPadding: ({
        start: Appearance.button.textButtonHorizontalPadding,
        top: Appearance.button.classicVerticalPadding,
        end: Appearance.button.textButtonWithIconEndPadding,
        bottom: Appearance.button.classicVerticalPadding
    })
    readonly property var extraSmallContentPadding: _padFor("extraSmall")
    readonly property var smallContentPadding: _padFor("small")
    readonly property var mediumContentPadding: _padFor("medium")
    readonly property var largeContentPadding: _padFor("large")
    readonly property var extraLargeContentPadding: _padFor("extraLarge")

    readonly property Component _colorsFactory: Component { ButtonColors {} }
    readonly property Component _shapesFactory: Component { ButtonShapes {} }
    readonly property Component _elevationFactory: Component { ButtonElevation {} }

    function _keyForHeight(h) {
        if (h < minHeight) return "extraSmall";
        if (h < mediumContainerHeight) return "small";
        if (h < largeContainerHeight) return "medium";
        if (h < extraLargeContainerHeight) return "large";
        return "extraLarge";
    }
    function _shapeKey(h) {
        if (h <= (extraSmallContainerHeight + minHeight) / 2) return "extraSmall";
        if (h <= (minHeight + mediumContainerHeight) / 2) return "small";
        if (h <= (mediumContainerHeight + largeContainerHeight) / 2) return "medium";
        if (h <= (largeContainerHeight + extraLargeContainerHeight) / 2) return "large";
        return "extraLarge";
    }
    function _padFor(key) {
        const s = Appearance.button.sizes[key];
        return { start: s.padding, top: s.verticalPadding, end: s.padding, bottom: s.verticalPadding };
    }

    function shapes(overrides = {}) {
        return _shapesFactory.createObject(null, overrides);
    }
    function shapesFor(height) {
        const s = Appearance.button.sizes[_shapeKey(height)];
        return _shapesFactory.createObject(null, { shape: Appearance.shapes.full, pressedShape: s.pressed });
    }
    function squareShapesFor(height) {
        const s = Appearance.button.sizes[_shapeKey(height)];
        return _shapesFactory.createObject(null, { shape: s.square, pressedShape: s.pressed });
    }
    function contentPaddingFor(buttonHeight, hasStartIcon = false, hasEndIcon = false) {
        // With touch sizing the leading/trailing icon tokens equal the text paddings.
        return _padFor(_keyForHeight(buttonHeight));
    }
    function iconSizeFor(height) {
        return Appearance.button.sizes[_keyForHeight(height)].icon;
    }
    function iconSpacingFor(height) {
        return Appearance.button.sizes[_keyForHeight(height)].gap;
    }
    function textStyleFor(height) {
        return Appearance.button.sizes[_keyForHeight(height)].font;
    }
    function outlineWidthFor(height) {
        return Appearance.button.sizes[_keyForHeight(height)].outline;
    }

    function buttonColors(overrides = {}) {
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: Theme.colors.primary,
            contentColor: Theme.colors.onPrimary,
            disabledContainerColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.button.disabledContainerOpacity),
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurfaceVariant, Appearance.button.disabledContentOpacity)
        }, overrides));
    }
    function elevatedButtonColors(overrides = {}) {
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: Theme.colors.surfaceContainerLow,
            contentColor: Theme.colors.primary,
            disabledContainerColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.button.disabledContainerOpacity),
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurfaceVariant, Appearance.button.disabledContentOpacity)
        }, overrides));
    }
    function filledTonalButtonColors(overrides = {}) {
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: Theme.colors.secondaryContainer,
            contentColor: Theme.colors.onSecondaryContainer,
            disabledContainerColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.button.tonalDisabledContainerOpacity),
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurfaceVariant, Appearance.button.disabledContentOpacity)
        }, overrides));
    }
    function outlinedButtonColors(overrides = {}) {
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: "transparent",
            contentColor: Theme.colors.onSurfaceVariant,
            disabledContainerColor: "transparent",
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurfaceVariant, Appearance.button.disabledContentOpacity)
        }, overrides));
    }
    function textButtonColors(overrides = {}) {
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: "transparent",
            contentColor: Theme.colors.primary,
            disabledContainerColor: "transparent",
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurfaceVariant, Appearance.button.disabledContentOpacity)
        }, overrides));
    }

    function buttonElevation(overrides = {}) {
        return _elevationFactory.createObject(null, Object.assign({
            defaultElevation: 0, pressedElevation: 0, focusedElevation: 0, hoveredElevation: 1, disabledElevation: 0
        }, overrides));
    }
    function elevatedButtonElevation(overrides = {}) {
        return _elevationFactory.createObject(null, Object.assign({
            defaultElevation: 1, pressedElevation: 1, focusedElevation: 1, hoveredElevation: 3, disabledElevation: 0
        }, overrides));
    }
    function filledTonalButtonElevation(overrides = {}) {
        return _elevationFactory.createObject(null, Object.assign({
            defaultElevation: 0, pressedElevation: 0, focusedElevation: 0, hoveredElevation: 1, disabledElevation: 0
        }, overrides));
    }

    function outlinedButtonBorder(enabled = true, height = minHeight) {
        return {
            width: outlineWidthFor(height),
            color: enabled ? Theme.colors.outlineVariant
                : ColorScheme.applyAlpha(Theme.colors.outlineVariant, Appearance.button.disabledOutlineOpacity)
        };
    }
}
