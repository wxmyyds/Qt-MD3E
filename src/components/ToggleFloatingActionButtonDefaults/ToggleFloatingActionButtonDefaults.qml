pragma Singleton
import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root

    function containerColor(initialColor = Theme.colors.primaryContainer, finalColor = Theme.colors.primary) {
        return p => ColorScheme.mix(finalColor, initialColor, Math.max(0, Math.min(1, p)));
    }
    function iconColor(initialColor = Theme.colors.onPrimaryContainer, finalColor = Theme.colors.onPrimary) {
        return p => ColorScheme.mix(finalColor, initialColor, Math.max(0, Math.min(1, p)));
    }
    function containerSize(initialSize = 56, finalSize = Appearance.fabMenu.closeSize) {
        return p => initialSize + (finalSize - initialSize) * p;
    }
    function containerSizeMedium() {
        return containerSize(80, Appearance.fabMenu.closeSize);
    }
    function containerSizeLarge() {
        return containerSize(96, Appearance.fabMenu.closeSize);
    }
    function containerCornerRadius(initialRadius = 16, finalRadius = Appearance.fabMenu.closeSize / 2) {
        return p => initialRadius + (finalRadius - initialRadius) * p;
    }
    function containerCornerRadiusMedium() {
        return containerCornerRadius(20, Appearance.fabMenu.closeSize / 2);
    }
    function containerCornerRadiusLarge() {
        return containerCornerRadius(28, Appearance.fabMenu.closeSize / 2);
    }
    function iconSize(initialSize = 24, finalSize = Appearance.fabMenu.closeIcon) {
        return p => initialSize + (finalSize - initialSize) * p;
    }
    function iconSizeMedium() {
        return iconSize(28, Appearance.fabMenu.closeIcon);
    }
    function iconSizeLarge() {
        return iconSize(36, Appearance.fabMenu.closeIcon);
    }
}
