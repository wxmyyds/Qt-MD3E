pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Item {
    width: 440
    height: 668
    component Back: M.IconButton {
        Accessible.name: "返回"
        onClick: () => {}
        MaterialSymbol { text: "arrow_back" }
    }
    component Actions: Row {
        M.IconButton {
            Accessible.name: "排序"
            onClick: () => {}
            MaterialSymbol { text: "sort" }
        }
        M.IconButton {
            Accessible.name: "更多操作"
            onClick: () => {}
            MaterialSymbol { text: "more_vert" }
        }
    }
    component Medium: M.MediumFlexibleTopAppBar {
        width: parent.width
        title: Text { text: "我的文件" }
        navigationIcon: Back {}
        actions: Actions {}
    }
    component Large: M.LargeFlexibleTopAppBar {
        width: parent.width
        title: Text { text: "我的文件" }
        navigationIcon: Back {}
        actions: Actions {}
    }
    Column {
        x: 20
        y: 20
        width: parent.width - 40
        spacing: 16
        Medium {}
        Medium { subtitle: Text { text: "最近更新 · 24 个项目" } }
        Large {}
        Large { subtitle: Text { text: "最近更新 · 24 个项目" } }
        Large {
            subtitle: Text { text: "最近更新 · 24 个项目" }
            scrollBehavior: M.TopAppBarDefaults.ExitUntilCollapsedScrollBehavior {
                state: M.TopAppBarState { initialHeightOffset: -88 }
            }
        }
    }
}
