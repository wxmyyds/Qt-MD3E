pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Item {
    id: scene
    width: 440
    height: 368
    readonly property var captions: ["相册", "共享", "收藏"]
    readonly property var symbols: ["photo_library", "group", "favorite"]

    component Entries: Repeater {
        id: entries
        required property M.PrimaryTabRow row
        property bool showIcons: true
        property bool showText: true
        model: scene.captions.length
        M.Tab {
            id: tab
            required property int index
            Accessible.name: scene.captions[index]
            selected: entries.row.selectedTabIndex === index
            onClick: () => entries.row.selectedTabIndex = index
            text: entries.showText ? caption : null
            icon: entries.showIcons ? symbol : null
            Component { id: caption; Text { text: scene.captions[tab.index] } }
            Component {
                id: symbol
                MaterialSymbol { text: scene.symbols[tab.index]; fill: tab.selected ? 1 : 0 }
            }
        }
    }
    Column {
        x: 20
        y: 20
        width: scene.width - 40
        spacing: 16
        M.PrimaryTabRow {
            id: stacked
            width: parent.width
            selectedTabIndex: 0
            Entries { row: stacked }
        }
        M.PrimaryTabRow {
            id: textOnly
            width: parent.width
            selectedTabIndex: 1
            Entries { row: textOnly; showIcons: false }
        }
        M.PrimaryTabRow {
            id: iconsOnly
            width: parent.width
            selectedTabIndex: 2
            Entries { row: iconsOnly; showText: false }
        }
        M.PrimaryTabRow {
            id: customRow
            width: parent.width
            selectedTabIndex: 1
            Repeater {
                model: scene.captions.length
                M.Tab {
                    id: tab
                    required property int index
                    Accessible.name: scene.captions[index]
                    Accessible.description: index === 1 ? "3 条新消息" : ""
                    selected: customRow.selectedTabIndex === index
                    onClick: () => customRow.selectedTabIndex = index
                    content: Row {
                        id: group
                        spacing: 6
                        Text {
                            text: scene.captions[tab.index]
                            color: group.parent.contentColor
                            font.family: Typography.titleSmall.family
                            font.pixelSize: Typography.titleSmall.pixelSize
                            font.weight: Typography.titleSmall.weight
                        }
                        M.Badge {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: tab.index === 1
                            Text { text: "3" }
                        }
                    }
                }
            }
        }
        M.SecondaryTabRow {
            id: inlineRow
            width: parent.width
            selectedTabIndex: 0
            Repeater {
                model: scene.captions.length
                M.LeadingIconTab {
                    id: tab
                    required property int index
                    selected: inlineRow.selectedTabIndex === index
                    onClick: () => inlineRow.selectedTabIndex = index
                    text: Text { text: scene.captions[tab.index] }
                    icon: MaterialSymbol { text: scene.symbols[tab.index]; fill: tab.selected ? 1 : 0 }
                }
            }
        }
    }
}
