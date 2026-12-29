pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    id: root

    readonly property real spacing: Appearance.splitButton.spacing
    readonly property real leadingIconSize: 20
    readonly property real trailingIconSize: 22

    readonly property real extraSmallContainerHeight: Appearance.button.sizes.extraSmall.height
    readonly property real smallContainerHeight: Appearance.button.sizes.small.height
    readonly property real mediumContainerHeight: Appearance.button.sizes.medium.height
    readonly property real largeContainerHeight: Appearance.button.sizes.large.height
    readonly property real extraLargeContainerHeight: Appearance.button.sizes.extraLarge.height

    readonly property Component _shapesFactory: Component { SplitButtonShapes {} }

    function _keyForHeight(h) { return ButtonDefaults._keyForHeight(h); }
    function _asym(topStart, topEnd, bottomEnd, bottomStart) {
        return { topStart, topEnd, bottomEnd, bottomStart };
    }

    function shapes(overrides = {}) {
        return _shapesFactory.createObject(null, overrides);
    }
    function leadingButtonShapesFor(height = smallContainerHeight) {
        const key = _keyForHeight(height);
        const s = Appearance.splitButton.sizes[key];
        return _shapesFactory.createObject(null, {
            shape: _asym(Appearance.shapes.full, s.inner, s.inner, Appearance.shapes.full),
            pressedShape: _asym(Appearance.shapes.full, s.active, s.active, Appearance.shapes.full),
            checkedShape: null
        });
    }
    function trailingButtonShapesFor(height = smallContainerHeight) {
        const key = _keyForHeight(height);
        const s = Appearance.splitButton.sizes[key];
        return _shapesFactory.createObject(null, {
            shape: _asym(s.inner, Appearance.shapes.full, Appearance.shapes.full, s.inner),
            pressedShape: _asym(s.active, Appearance.shapes.full, Appearance.shapes.full, s.active),
            checkedShape: Appearance.shapes.full
        });
    }
    function leadingButtonContentPaddingFor(height = smallContainerHeight) {
        const key = _keyForHeight(height);
        const bs = Appearance.button.sizes[key];
        const ss = Appearance.splitButton.sizes[key];
        return { start: bs.padding, top: bs.verticalPadding, end: ss.endPadding, bottom: bs.verticalPadding };
    }
    function trailingButtonContentPaddingFor(height = smallContainerHeight) {
        return { start: 0, top: 0, end: 0, bottom: 0 };
    }
    function leadingButtonIconSizeFor(height = smallContainerHeight) {
        return ButtonDefaults.iconSizeFor(height);
    }
    function trailingButtonIconSizeFor(height = smallContainerHeight) {
        return Appearance.splitButton.sizes[_keyForHeight(height)].arrow;
    }
    function trailingButtonWidthFor(height = smallContainerHeight) {
        return Appearance.splitButton.sizes[_keyForHeight(height)].width;
    }

    component LeadingButton: SplitButtonSegment {
        _isTrailing: false
        colors: ButtonDefaults.buttonColors()
        elevation: ButtonDefaults.buttonElevation()
    }
    component TrailingButton: SplitButtonSegment {
        _isTrailing: true
        colors: ButtonDefaults.buttonColors()
        elevation: ButtonDefaults.buttonElevation()
    }
    component TonalLeadingButton: SplitButtonSegment {
        _isTrailing: false
        colors: ButtonDefaults.filledTonalButtonColors()
        elevation: ButtonDefaults.filledTonalButtonElevation()
    }
    component TonalTrailingButton: SplitButtonSegment {
        _isTrailing: true
        colors: ButtonDefaults.filledTonalButtonColors()
        elevation: ButtonDefaults.filledTonalButtonElevation()
    }
    component OutlinedLeadingButton: SplitButtonSegment {
        _isTrailing: false
        colors: ButtonDefaults.outlinedButtonColors()
        elevation: null
        border: ButtonDefaults.outlinedButtonBorder(enabled, Math.max(minContainerHeight, height))
    }
    component OutlinedTrailingButton: SplitButtonSegment {
        _isTrailing: true
        colors: ButtonDefaults.outlinedButtonColors()
        elevation: null
        border: ButtonDefaults.outlinedButtonBorder(enabled, Math.max(minContainerHeight, height))
    }
    component ElevatedLeadingButton: SplitButtonSegment {
        _isTrailing: false
        colors: ButtonDefaults.elevatedButtonColors()
        elevation: ButtonDefaults.elevatedButtonElevation()
    }
    component ElevatedTrailingButton: SplitButtonSegment {
        _isTrailing: true
        colors: ButtonDefaults.elevatedButtonColors()
        elevation: ButtonDefaults.elevatedButtonElevation()
    }
}
