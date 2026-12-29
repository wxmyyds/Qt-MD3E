pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Item {
    width: 456
    height: 332

    function prepare() { entry.searchState.animateToExpanded(); }

    Entry { id: entry; anchors.fill: parent }
    M.ExpandedFullScreenContainedSearchBar {
        state: entry.searchState
        inputField: entry.editor
        content: entry.suggestions
    }
}
