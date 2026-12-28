pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Item {
    id: scene
    width: 456
    height: 104
    readonly property M.SearchBarState searchState: M.SearchBarState {}
    readonly property QtObject query: QtObject { property string text: "" }
    readonly property bool expanded: searchState.targetValue === M.SearchBarState.Expanded

    readonly property Component editor: M.SearchBarDefaults.InputField {
        textFieldState: scene.query
        searchBarState: scene.searchState
        placeholder: Text { text: "搜索地点" }
        leadingIcon: M.IconButton {
            Accessible.name: scene.expanded ? "返回" : "搜索"
            onClick: () => scene.expanded ? scene.searchState.animateToCollapsed() : scene.searchState.animateToExpanded()
            MaterialSymbol { text: scene.expanded ? "arrow_back" : "search" }
        }
        trailingIcon: M.IconButton {
            Accessible.name: "语音输入"
            onClick: () => {}
            MaterialSymbol { text: "mic"; fill: 0 }
        }
    }
    readonly property Component suggestions: Column {
        topPadding: 8
        bottomPadding: 8
        Repeater {
            model: ["城市图书馆", "滨江公园", "自然博物馆", "中央车站"]
            M.ListItem {
                id: suggestion
                required property string modelData
                width: parent.width
                colors: M.ListItemDefaults.colors({ containerColor: "transparent" })
                leadingContent: MaterialSymbol { text: "history" }
                content: Text { text: suggestion.modelData }
                trailingContent: MaterialSymbol { text: "north_west" }
                onClick: () => {
                    scene.query.text = suggestion.modelData;
                    scene.searchState.animateToCollapsed();
                }
            }
        }
    }
    M.SearchBar {
        x: 24
        y: 24
        width: parent.width - 48
        state: scene.searchState
        inputField: scene.editor
    }
}
