pragma Singleton
import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root

    enum IconButtonWidthOption {
        Narrow = 0,
        Uniform = 1,
        Wide = 2
    }

    readonly property real extraSmallIconSize: Appearance.iconButton.sizes.extraSmall.icon
    readonly property real smallIconSize: Appearance.iconButton.sizes.small.icon
    readonly property real mediumIconSize: Appearance.iconButton.sizes.medium.icon
    readonly property real largeIconSize: Appearance.iconButton.sizes.large.icon
    readonly property real extraLargeIconSize: Appearance.iconButton.sizes.extraLarge.icon

    readonly property real standardShape: Appearance.shapes.full
    readonly property real filledShape: Appearance.shapes.full
    readonly property real filledTonalShape: Appearance.shapes.full
    readonly property real outlinedShape: Appearance.shapes.full

    readonly property real extraSmallRoundShape: Appearance.shapes.full
    readonly property real smallRoundShape: Appearance.shapes.full
    readonly property real mediumRoundShape: Appearance.shapes.full
    readonly property real largeRoundShape: Appearance.shapes.full
    readonly property real extraLargeRoundShape: Appearance.shapes.full

    readonly property real extraSmallSquareShape: Appearance.iconButton.sizes.extraSmall.square
    readonly property real smallSquareShape: Appearance.iconButton.sizes.small.square
    readonly property real mediumSquareShape: Appearance.iconButton.sizes.medium.square
    readonly property real largeSquareShape: Appearance.iconButton.sizes.large.square
    readonly property real extraLargeSquareShape: Appearance.iconButton.sizes.extraLarge.square

    readonly property real extraSmallPressedShape: Appearance.iconButton.sizes.extraSmall.pressed
    readonly property real smallPressedShape: Appearance.iconButton.sizes.small.pressed
    readonly property real mediumPressedShape: Appearance.iconButton.sizes.medium.pressed
    readonly property real largePressedShape: Appearance.iconButton.sizes.large.pressed
    readonly property real extraLargePressedShape: Appearance.iconButton.sizes.extraLarge.pressed

    readonly property real extraSmallSelectedRoundShape: Appearance.iconButton.sizes.extraSmall.square
    readonly property real smallSelectedRoundShape: Appearance.iconButton.sizes.small.square
    readonly property real mediumSelectedRoundShape: Appearance.iconButton.sizes.medium.square
    readonly property real largeSelectedRoundShape: Appearance.iconButton.sizes.large.square
    readonly property real extraLargeSelectedRoundShape: Appearance.iconButton.sizes.extraLarge.square

    readonly property real extraSmallSelectedSquareShape: Appearance.shapes.full
    readonly property real smallSelectedSquareShape: Appearance.shapes.full
    readonly property real mediumSelectedSquareShape: Appearance.shapes.full
    readonly property real largeSelectedSquareShape: Appearance.shapes.full
    readonly property real extraLargeSelectedSquareShape: Appearance.shapes.full

    readonly property Component _colorsFactory: Component { IconButtonColors {} }
    readonly property Component _toggleColorsFactory: Component { IconToggleButtonColors {} }
    readonly property Component _shapesFactory: Component { IconButtonShapes {} }
    readonly property Component _toggleShapesFactory: Component { IconToggleButtonShapes {} }

    function _widthKey(opt) {
        if (opt === IconButtonDefaults.Narrow) return "narrow";
        if (opt === IconButtonDefaults.Wide) return "wide";
        return "uniform";
    }
    function _sizeKeyForHeight(h) {
        if (h <= 34) return "extraSmall";
        if (h <= 46) return "small";
        if (h <= 72) return "medium";
        if (h <= 112) return "large";
        return "extraLarge";
    }
    function _containerSize(sizeKey, opt = IconButtonDefaults.Uniform) {
        const s = Appearance.iconButton.sizes[sizeKey];
        return Qt.size(s.widths[_widthKey(opt)], s.height);
    }

    function extraSmallContainerSize(opt = IconButtonDefaults.Uniform) { return _containerSize("extraSmall", opt); }
    function smallContainerSize(opt = IconButtonDefaults.Uniform) { return _containerSize("small", opt); }
    function mediumContainerSize(opt = IconButtonDefaults.Uniform) { return _containerSize("medium", opt); }
    function largeContainerSize(opt = IconButtonDefaults.Uniform) { return _containerSize("large", opt); }
    function extraLargeContainerSize(opt = IconButtonDefaults.Uniform) { return _containerSize("extraLarge", opt); }

    function iconSizeFor(height) {
        return Appearance.iconButton.sizes[_sizeKeyForHeight(height)].icon;
    }
    function outlineWidthFor(height) {
        return Appearance.iconButton.sizes[_sizeKeyForHeight(height)].outline;
    }

    function shapes(overrides = {}) {
        const base = overrides.shape ?? smallRoundShape;
        return _shapesFactory.createObject(null, Object.assign({
            shape: base,
            pressedShape: overrides.pressedShape ?? smallPressedShape
        }, overrides));
    }
    function shapesFor(height, square = false) {
        const s = Appearance.iconButton.sizes[_sizeKeyForHeight(height)];
        return _shapesFactory.createObject(null, {
            shape: square ? s.square : Appearance.shapes.full,
            pressedShape: s.pressed
        });
    }
    function toggleableShapes(overrides = {}) {
        const base = overrides.shape ?? smallRoundShape;
        return _toggleShapesFactory.createObject(null, Object.assign({
            shape: base,
            pressedShape: overrides.pressedShape ?? smallPressedShape,
            checkedShape: overrides.checkedShape ?? smallSelectedRoundShape
        }, overrides));
    }
    function toggleableShapesFor(height, square = false) {
        const s = Appearance.iconButton.sizes[_sizeKeyForHeight(height)];
        return _toggleShapesFactory.createObject(null, {
            shape: square ? s.square : Appearance.shapes.full,
            pressedShape: s.pressed,
            checkedShape: square ? Appearance.shapes.full : s.square
        });
    }

    function iconButtonColors(overrides = {}) {
        const hasExplicitContent = Object.prototype.hasOwnProperty.call(overrides, "contentColor");
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: "transparent",
            contentColor: Theme.colors.onSurfaceVariant,
            disabledContainerColor: "transparent",
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContentOpacity),
            _followHostContentColor: !hasExplicitContent
        }, overrides));
    }
    function iconButtonVibrantColors(overrides = {}) {
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: "transparent",
            contentColor: Theme.colors.onSurfaceVariant,
            disabledContainerColor: "transparent",
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurfaceVariant, Appearance.iconButton.disabledContentOpacity),
            _followHostContentColor: false
        }, overrides));
    }
    function filledIconButtonColors(overrides = {}) {
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: Theme.colors.primary,
            contentColor: Theme.colors.onPrimary,
            disabledContainerColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContainerOpacity),
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContentOpacity),
            _followHostContentColor: false
        }, overrides));
    }
    function filledTonalIconButtonColors(overrides = {}) {
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: Theme.colors.secondaryContainer,
            contentColor: Theme.colors.onSecondaryContainer,
            disabledContainerColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContainerOpacity),
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContentOpacity),
            _followHostContentColor: false
        }, overrides));
    }
    function outlinedIconButtonColors(overrides = {}) {
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: "transparent",
            contentColor: Theme.colors.onSurfaceVariant,
            disabledContainerColor: "transparent",
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContentOpacity),
            _followHostContentColor: false
        }, overrides));
    }

    function iconToggleButtonColors(overrides = {}) {
        const hasExplicit = Object.keys(overrides).length > 0;
        return _toggleColorsFactory.createObject(null, Object.assign({
            containerColor: "transparent",
            contentColor: Theme.colors.onSurfaceVariant,
            disabledContainerColor: "transparent",
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContentOpacity),
            checkedContainerColor: "transparent",
            checkedContentColor: Theme.colors.primary,
            _followToolbarColors: !hasExplicit
        }, overrides));
    }
    function iconToggleButtonVibrantColors(overrides = {}) {
        return _toggleColorsFactory.createObject(null, Object.assign({
            containerColor: "transparent",
            contentColor: Theme.colors.onSurfaceVariant,
            disabledContainerColor: "transparent",
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurfaceVariant, Appearance.iconButton.disabledContentOpacity),
            checkedContainerColor: "transparent",
            checkedContentColor: Theme.colors.primary,
            _followToolbarColors: false
        }, overrides));
    }
    function filledIconToggleButtonColors(overrides = {}) {
        return _toggleColorsFactory.createObject(null, Object.assign({
            containerColor: Theme.colors.surfaceContainer,
            contentColor: Theme.colors.onSurfaceVariant,
            disabledContainerColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContainerOpacity),
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContentOpacity),
            checkedContainerColor: Theme.colors.primary,
            checkedContentColor: Theme.colors.onPrimary,
            _followToolbarColors: false
        }, overrides));
    }
    function filledTonalIconToggleButtonColors(overrides = {}) {
        const hasExplicit = Object.keys(overrides).length > 0;
        return _toggleColorsFactory.createObject(null, Object.assign({
            containerColor: Theme.colors.secondaryContainer,
            contentColor: Theme.colors.onSecondaryContainer,
            disabledContainerColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContainerOpacity),
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContentOpacity),
            checkedContainerColor: Theme.colors.secondary,
            checkedContentColor: Theme.colors.onSecondary,
            _followToolbarColors: !hasExplicit
        }, overrides));
    }
    function outlinedIconToggleButtonColors(overrides = {}) {
        return _toggleColorsFactory.createObject(null, Object.assign({
            containerColor: "transparent",
            contentColor: Theme.colors.onSurfaceVariant,
            disabledContainerColor: "transparent",
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContentOpacity),
            checkedContainerColor: Theme.colors.inverseSurface,
            checkedContentColor: Theme.colors.inverseOnSurface,
            _followToolbarColors: false
        }, overrides));
    }
    function outlinedIconToggleButtonVibrantColors(overrides = {}) {
        return outlinedIconToggleButtonColors(overrides);
    }

    function outlinedIconButtonBorder(enabled = true, height = 40) {
        return {
            width: outlineWidthFor(height),
            color: enabled ? Theme.colors.outlineVariant
                : ColorScheme.applyAlpha(Theme.colors.onSurface, 0.12)
        };
    }
    function outlinedIconToggleButtonBorder(enabled = true, checked = false, height = 40) {
        if (checked) return null;
        return outlinedIconButtonBorder(enabled, height);
    }
    function outlinedIconToggleButtonVibrantBorder(enabled = true, checked = false, height = 40) {
        return outlinedIconToggleButtonBorder(enabled, checked, height);
    }
}
