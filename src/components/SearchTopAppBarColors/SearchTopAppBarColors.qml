import QtQuick
import MD3E.Theme

QtObject {
    id: root
    property SearchBarColors searchBarColors: SearchBarDefaults.colors({
        containerColor: Appearance.appBar.searchContainerColor
    })
    property color scrolledSearchBarContainerColor: Appearance.appBar.scrolledSearchContainerColor
    property color appBarContainerColor: Appearance.appBar.containerColor
    property color scrolledAppBarContainerColor: Appearance.appBar.scrolledContainerColor
    property color appBarNavigationIconColor: Appearance.appBar.navigationIconColor
    property color appBarActionIconColor: Appearance.appBar.actionIconColor

    function copy(overrides = {}) {
        return SearchBarDefaults.searchTopAppBarColors(Object.assign({
            searchBarColors: root.searchBarColors,
            scrolledSearchBarContainerColor: root.scrolledSearchBarContainerColor,
            appBarContainerColor: root.appBarContainerColor,
            scrolledAppBarContainerColor: root.scrolledAppBarContainerColor,
            appBarNavigationIconColor: root.appBarNavigationIconColor,
            appBarActionIconColor: root.appBarActionIconColor
        }, overrides));
    }
}
