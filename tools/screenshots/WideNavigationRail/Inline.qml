pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Item {
    id: scene
    width: 400
    height: 422
    property int current: 0
    readonly property var sections: ["收件箱", "已加星标", "已发送", "草稿"]
    readonly property var symbols: ["inbox", "star", "send", "drafts"]

    component MailRail: M.WideNavigationRail {
        id: rail
        height: scene.height
        readonly property bool expanded: state.targetValue === M.WideNavigationRailValue.Expanded
        header: M.IconButton {
            Accessible.name: "切换导航轨"
            onClick: () => rail.state.toggle()
            MaterialSymbol { text: rail.expanded ? "menu_open" : "menu" }
        }
        Repeater {
            model: scene.sections.length
            M.WideNavigationRailItem {
                id: destination
                required property int index
                railExpanded: rail.expanded
                selected: scene.current === index
                onClick: () => scene.current = index
                icon: MaterialSymbol {
                    text: scene.symbols[destination.index]
                    fill: destination.selected ? 1 : 0
                }
                label: Text { text: scene.sections[destination.index] }
            }
        }
    }
    MailRail { x: 20 }
    M.VerticalDivider { x: 148; y: 20; height: scene.height - 40 }
    MailRail {
        x: 160
        state: M.WideNavigationRailState { initialValue: M.WideNavigationRailValue.Expanded }
    }
}
