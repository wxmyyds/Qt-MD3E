pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Item {
    width: 440
    height: 272
    component Back: M.IconButton {
        Accessible.name: "返回"
        onClick: () => {}
        MaterialSymbol { text: "arrow_back" }
    }
    component Actions: Row {
        M.IconButton {
            Accessible.name: "搜索"
            onClick: () => {}
            MaterialSymbol { text: "search" }
        }
        M.IconButton {
            Accessible.name: "更多操作"
            onClick: () => {}
            MaterialSymbol { text: "more_vert" }
        }
    }
    Column {
        x: 20
        y: 20
        width: parent.width - 40
        spacing: 20
        M.TopAppBar {
            width: parent.width
            title: Text { text: "旅行手记" }
            navigationIcon: Back {}
            actions: Actions {}
        }
        M.CenterAlignedTopAppBar {
            width: parent.width
            title: Text { text: "旅行手记" }
            subtitle: Text { text: "12 篇笔记" }
            navigationIcon: Back {}
            actions: Actions {}
        }
        M.TopAppBar {
            width: parent.width
            title: Text { text: "旅行手记" }
            subtitle: Text { text: "12 篇笔记" }
            navigationIcon: Back {}
            actions: Actions {}
            scrollBehavior: M.TopAppBarDefaults.PinnedScrollBehavior {
                state: M.TopAppBarState { initialContentOffset: -64 }
            }
        }
    }
}
