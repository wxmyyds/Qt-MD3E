pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

Column {
    id: example
    required property QtObject settings
    required property color backdrop
    function canRelease() {
        return !primary.current && !secondary.current && !categories.current && !venues.current
            && !categoryRow.scrollState.value && !categoryRow.scrollState.isScrollInProgress
            && !venueRow.scrollState.value && !venueRow.scrollState.isScrollInProgress;
    }
    spacing: 16
    LayoutMirroring.enabled: settings.rtl
    LayoutMirroring.childrenInherit: true

    readonly property var events: [
        { category: "音乐现场", icon: "music_note", venue: "滨江露天剧场", title: "落日爵士音乐会", time: "周五 18:30" },
        { category: "艺术展览", icon: "palette", venue: "南岸当代美术馆", title: "海风与光影摄影展", time: "周六 10:00" },
        { category: "电影放映", icon: "movie", venue: "山谷艺术电影院", title: "夏夜短片精选", time: "周六 20:00" },
        { category: "手作工坊", icon: "brush", venue: "北街陶艺工作室", title: "手捏一只早餐杯", time: "周日 09:30" },
        { category: "自然观察", icon: "forest", venue: "西溪湿地公园", title: "跟着鸟鸣逛湿地", time: "周日 07:00" },
        { category: "阅读分享", icon: "menu_book", venue: "旧车站独立书店", title: "旅行作家见面会", time: "周日 14:00" },
        { category: "戏剧演出", icon: "theater_comedy", venue: "城市实验小剧场", title: "即兴喜剧之夜", time: "周日 19:30" }
    ]

    component Section: Column {
        id: section
        required property string heading
        required property var entries
        property int current: 0
        readonly property var event: entries[current]
        default property alias row: host.data
        width: Math.min(example.width, 640)
        spacing: 6

        Text {
            width: parent.width
            text: section.heading
            horizontalAlignment: Text.AlignLeft
            color: Theme.colors.onSurface
            font.family: Typography.titleMedium.family
            font.pixelSize: Typography.titleMedium.pixelSize
            font.weight: Typography.titleMedium.weight
        }
        Column {
            width: parent.width
            Item {
                id: host
                width: parent.width
                implicitHeight: childrenRect.height
                enabled: example.settings.enabled
            }
            Rectangle {
                width: parent.width
                implicitHeight: details.implicitHeight + 20
                color: example.backdrop
                bottomLeftRadius: Appearance.rounding.large
                bottomRightRadius: Appearance.rounding.large
                RowLayout {
                    id: details
                    anchors.centerIn: parent
                    width: parent.width - 32
                    spacing: 12
                    Rectangle {
                        implicitWidth: 40
                        implicitHeight: 40
                        radius: 12
                        color: Theme.colors.secondaryContainer
                        MaterialSymbol {
                            anchors.centerIn: parent
                            text: section.event.icon
                            color: Theme.colors.onSecondaryContainer
                            Accessible.ignored: true
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Text {
                            objectName: section.objectName + "-title"
                            Layout.fillWidth: true
                            text: section.event.title
                            horizontalAlignment: Text.AlignLeft
                            elide: Text.ElideRight
                            color: Theme.colors.onSurface
                            font.family: Typography.titleSmall.family
                            font.pixelSize: Typography.titleSmall.pixelSize
                            font.weight: Typography.titleSmall.weight
                        }
                        Text {
                            Layout.fillWidth: true
                            text: section.event.time + "  ·  " + section.event.venue
                            horizontalAlignment: Text.AlignLeft
                            wrapMode: Text.Wrap
                            color: Theme.colors.onSurfaceVariant
                            font.family: Typography.bodySmall.family
                            font.pixelSize: Typography.bodySmall.pixelSize
                        }
                    }
                }
            }
        }
    }

    Section {
        id: primary
        objectName: "tabs-primary"
        heading: "主选项卡 · 城市活动"
        entries: [example.events[0], example.events[3], example.events[2]]
        M.PrimaryTabRow {
            objectName: "primaryTabRow"
            width: parent.width
            selectedTabIndex: primary.current
            Repeater {
                model: [{ label: "发现", icon: "explore" }, { label: "收藏", icon: "bookmark" }, { label: "票夹", icon: "confirmation_number" }]
                delegate: M.Tab {
                    id: destination
                    required property int index
                    required property var modelData
                    objectName: "tabs-primary-" + index
                    Accessible.name: modelData.label
                    Accessible.description: index === 2 && example.settings.showBadge ? "有新票券" : ""
                    selected: primary.current === index
                    enabled: index !== 1 || !example.settings.disableSecond
                    onClick: () => primary.current = index
                    text: Text { text: destination.modelData.label }
                    icon: M.BadgedBox {
                        id: ticketIcon
                        property color color
                        badge: M.Badge {
                            objectName: "tabs-badge-" + destination.index
                            visible: destination.index === 2 && example.settings.showBadge
                        }
                        MaterialSymbol {
                            text: destination.modelData.icon
                            fill: destination.selected ? 1 : 0
                            iconSize: Appearance.tabs.iconSize
                            color: ticketIcon.color
                        }
                    }
                }
            }
        }
    }

    Section {
        id: secondary
        objectName: "tabs-secondary"
        heading: "次选项卡 · 周末日程"
        entries: [example.events[0], example.events[1], example.events[4]]
        M.SecondaryTabRow {
            objectName: "secondaryTabRow"
            width: parent.width
            selectedTabIndex: secondary.current
            Repeater {
                model: ["周五", "周六", "周日"]
                delegate: M.Tab {
                    id: day
                    required property int index
                    required property string modelData
                    objectName: "tabs-secondary-" + index
                    Accessible.name: modelData
                    selected: secondary.current === index
                    enabled: index !== 1 || !example.settings.disableSecond
                    onClick: () => secondary.current = index
                    text: Text { text: day.modelData }
                }
            }
        }
    }

    Section {
        id: categories
        objectName: "tabs-categories"
        heading: "可滚动主选项卡 · 按类别浏览"
        entries: example.events
        M.PrimaryScrollableTabRow {
            id: categoryRow
            objectName: "primaryScrollableTabRow"
            width: parent.width
            selectedTabIndex: categories.current
            Repeater {
                model: categories.entries
                delegate: M.LeadingIconTab {
                    id: category
                    required property int index
                    required property var modelData
                    objectName: "tabs-categories-" + index
                    Accessible.name: modelData.category
                    selected: categories.current === index
                    enabled: index !== 1 || !example.settings.disableSecond
                    onClick: () => categories.current = index
                    text: Text { text: category.modelData.category }
                    icon: MaterialSymbol { text: category.modelData.icon }
                }
            }
        }
    }

    Section {
        id: venues
        objectName: "tabs-venues"
        heading: "可滚动次选项卡 · 按场馆浏览"
        entries: example.events
        M.SecondaryScrollableTabRow {
            id: venueRow
            objectName: "secondaryScrollableTabRow"
            width: parent.width
            selectedTabIndex: venues.current
            Repeater {
                model: venues.entries
                delegate: M.Tab {
                    id: venue
                    required property int index
                    required property var modelData
                    objectName: "tabs-venues-" + index
                    Accessible.name: modelData.venue
                    selected: venues.current === index
                    enabled: index !== 1 || !example.settings.disableSecond
                    onClick: () => venues.current = index
                    text: Text { text: venue.modelData.venue }
                }
            }
        }
    }

    Connections {
        target: example.settings
        function onJumpToEdge(last) {
            categories.current = venues.current = last ? example.events.length - 1 : 0;
        }
    }
}
