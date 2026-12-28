pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    readonly property Component _colorsFactory: Component { TimeInputColors {} }

    function colors(overrides = {}) {
        return _colorsFactory.createObject(null, overrides);
    }

    function vibrantColors(overrides = {}) {
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: Theme.colors.surfaceContainerLowest,
            contentColor: Theme.colors.onSurface,
            periodSelectorBorderColor: "transparent",
            periodSelectorSelectedContainerColor: Theme.colors.primaryContainer,
            periodSelectorUnselectedContainerColor: Theme.colors.surfaceContainerLowest,
            periodSelectorSelectedContentColor: Theme.colors.onPrimaryContainer,
            periodSelectorUnselectedContentColor: Theme.colors.onSurfaceVariant
        }, overrides));
    }
}
