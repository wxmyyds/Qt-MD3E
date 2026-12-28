pragma Singleton
import QtQuick

QtObject {
    function iconPositionFor(railExpanded) {
        return railExpanded ? NavigationItemIconPosition.Start : NavigationItemIconPosition.Top;
    }
    function indicatorPadding(railExpanded) {
        return railExpanded ? { horizontal: 16, vertical: 16 } : { horizontal: 16, vertical: 4 };
    }
    function colors(overrides = {}) {
        return ShortNavigationBarItemDefaults.colors(overrides);
    }
}
