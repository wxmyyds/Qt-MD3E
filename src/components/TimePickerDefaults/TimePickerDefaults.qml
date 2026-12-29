pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    id: root

    readonly property Component _colorsFactory: Component { TimePickerColors {} }
    readonly property Component _shapesFactory: Component { TimePickerShapes {} }

    function colors(overrides = {}) {
        return _colorsFactory.createObject(null, overrides);
    }

    function vibrantColors(overrides = {}) {
        return _colorsFactory.createObject(null, Object.assign({
            clockDialColor: Theme.colors.surfaceContainerLowest,
            selectorColor: Theme.colors.primary,
            containerColor: Theme.colors.surfaceContainer,
            periodSelectorBorderColor: "transparent",
            clockDialSelectedContentColor: Theme.colors.onPrimary,
            clockDialUnselectedContentColor: Theme.colors.onSurface,
            periodSelectorSelectedContainerColor: Theme.colors.primaryContainer,
            periodSelectorUnselectedContainerColor: Theme.colors.surfaceContainerLowest,
            periodSelectorSelectedContentColor: Theme.colors.onPrimaryContainer,
            periodSelectorUnselectedContentColor: Theme.colors.onSurfaceVariant,
            timeSelectorSelectedContainerColor: Theme.colors.surfaceContainerLowest,
            timeSelectorUnselectedContainerColor: Theme.colors.surfaceContainerLowest,
            timeSelectorSelectedContentColor: Theme.colors.primary,
            timeSelectorUnselectedContentColor: Theme.colors.onSurface
        }, overrides));
    }

    function shapes(overrides = {}) {
        return _shapesFactory.createObject(null, overrides);
    }

    function layoutType() {
        return TimePickerLayoutType.Vertical;
    }
}
