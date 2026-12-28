import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    readonly property color _disabledInk: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.menu.disabledOpacity)

    property color textColor: Theme.colors.onSurface
    property color leadingIconColor: Theme.colors.onSurfaceVariant
    property color trailingIconColor: Theme.colors.onSurfaceVariant
    property color disabledTextColor: _disabledInk
    property color disabledLeadingIconColor: _disabledInk
    property color disabledTrailingIconColor: _disabledInk

    function resolveText(enabled) { return enabled ? textColor : disabledTextColor; }
    function resolveLeading(enabled) { return enabled ? leadingIconColor : disabledLeadingIconColor; }
    function resolveTrailing(enabled) { return enabled ? trailingIconColor : disabledTrailingIconColor; }

    function copy(overrides = {}) {
        return MenuDefaults.itemColors(Object.assign({
            textColor: root.textColor,
            leadingIconColor: root.leadingIconColor,
            trailingIconColor: root.trailingIconColor,
            disabledTextColor: root.disabledTextColor,
            disabledLeadingIconColor: root.disabledLeadingIconColor,
            disabledTrailingIconColor: root.disabledTrailingIconColor
        }, overrides));
    }
}
