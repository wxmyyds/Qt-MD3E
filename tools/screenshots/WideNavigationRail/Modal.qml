pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Item {
    width: 380
    height: 384

    function prepare() { rail.state.expand(); }

    M.ModalWideNavigationRail {
        id: rail
        height: parent.height
        hideOnCollapse: true
        property int current: 0
        readonly property bool expanded: state.targetValue === M.WideNavigationRailValue.Expanded
        header: M.IconButton {
            Accessible.name: "关闭导航轨"
            onClick: () => rail.state.collapse()
            MaterialSymbol { text: "menu_open" }
        }
        component Destination: M.WideNavigationRailItem {
            id: destination
            required property int index
            required property string symbol
            required property string caption
            railExpanded: rail.expanded
            selected: rail.current === index
            onClick: () => { rail.current = index; rail.state.collapse(); }
            icon: MaterialSymbol { text: destination.symbol; fill: destination.selected ? 1 : 0 }
            label: Text { text: destination.caption }
        }
        Destination { index: 0; symbol: "inbox"; caption: "收件箱" }
        Destination { index: 1; symbol: "star"; caption: "已加星标" }
        Destination { index: 2; symbol: "send"; caption: "已发送" }
        Destination { index: 3; symbol: "drafts"; caption: "草稿" }
    }
}
