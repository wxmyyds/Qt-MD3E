pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Item {
    width: 520
    height: 272
    component SearchHeader: M.SearchTopAppBar {
        id: header
        width: parent.width
        state: M.SearchBarState {}
        inputField: M.SearchBarDefaults.InputField {
            textFieldState: QtObject { property string text: "" }
            searchBarState: header.state
            placeholder: Text { text: "搜索地点" }
            leadingIcon: MaterialSymbol { text: "search"; iconSize: 24 }
        }
        navigationIcon: M.IconButton {
            Accessible.name: "菜单"
            onClick: () => {}
            MaterialSymbol { text: "menu" }
        }
        actions: M.IconButton {
            Accessible.name: "个人资料"
            onClick: () => {}
            MaterialSymbol { text: "account_circle"; fill: 0 }
        }
    }
    Column {
        x: 20
        y: 20
        width: parent.width - 40
        spacing: 20
        SearchHeader {}
        SearchHeader { searchBarWidth: M.SearchBarWidth.adaptive(); searchBarHorizontalAlignment: Qt.AlignLeft }
        SearchHeader {
            searchBarWidth: M.SearchBarWidth.adaptive(260)
            searchBarHorizontalAlignment: Qt.AlignRight
            scrollBehavior: M.SearchBarDefaults.EnterAlwaysSearchBarScrollBehavior {
                scrollState: M.SearchBarScrollState { initialContentOffset: -64 }
            }
        }
    }
}
