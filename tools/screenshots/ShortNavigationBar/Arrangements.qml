pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Item {
    id: scene
    width: 560
    height: 272
    readonly property var sections: ["首页", "浏览", "收藏"]
    readonly property var symbols: ["home", "explore", "bookmark"]

    component Destinations: M.ShortNavigationBar {
        id: bar
        width: scene.width - 40
        property int current: 0
        property bool showLabels: true
        property int placement: M.NavigationItemIconPosition.Top

        Repeater {
            model: scene.sections.length
            M.ShortNavigationBarItem {
                id: destination
                required property int index
                selected: bar.current === index
                onClick: () => bar.current = index
                iconPosition: bar.placement
                Accessible.name: scene.sections[index]
                icon: MaterialSymbol {
                    text: scene.symbols[destination.index]
                    fill: destination.selected ? 1 : 0
                }
                label: bar.showLabels ? caption : null
                Component { id: caption; Text { text: scene.sections[destination.index] } }
            }
        }
    }
    Column {
        x: 20
        y: 20
        spacing: 20
        Destinations {}
        Destinations {
            current: 1
            placement: M.NavigationItemIconPosition.Start
            arrangement: M.ShortNavigationBarArrangement.Centered
        }
        Destinations { current: 2; showLabels: false }
    }
}
