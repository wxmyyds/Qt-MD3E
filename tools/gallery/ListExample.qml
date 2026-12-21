import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    property string result: ""
    readonly property var entries: [
        { title: "阅读计划", detail: "本周的书单与笔记", icon: "folder" },
        { title: "山间来信", detail: "林晓 · 今天 10:30", avatar: "林" },
        { title: "稍后阅读", icon: "bookmarks" },
        { title: "城市漫步", detail: "沿着河边的小路，重新认识熟悉的街区。", icon: "map" },
        { title: "归档", icon: "archive" }
    ]
    spacing: 16
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 400
        radius: 24
        color: example.backdrop
        M.List {
            id: list
            objectName: "currentList"
            anchors.fill: parent
            anchors.margins: 16
            Accessible.name: "阅读列表"
            variant: example.settings.variant
            selectionMode: example.settings.selectionMode
            dividers: variant === "standard" && example.settings.dividers
            LayoutMirroring.enabled: example.settings.rtl
            LayoutMirroring.childrenInherit: true
            model: example.settings.longList ? 200 : example.entries.length
            onActivated: i => example.result = "已操作：" + example.entries[i % example.entries.length].title
            onActionTriggered: (i, n) => example.result = (n ? "分享：" : "收藏：") + example.entries[i % example.entries.length].title
            delegate: M.ListItem {
                readonly property var entry: example.entries[index % example.entries.length]
                text: entry.title + (example.settings.longList ? " " + (index + 1) : "")
                overline: index === 3 ? "推荐" : ""
                supportingText: entry.detail || ""
                iconName: entry.icon || ""
                avatarText: entry.avatar || ""
                enabled: !example.settings.disabled || index !== 2
                dragged: example.settings.dragged && index === 1
                trailingText: index === 2 ? "12" : ""
                expandedContent: index === 0 && example.settings.expandable && list.selectionMode === "singleAction" ? books : null
                actions: list.selectionMode === "multiAction" ? [{ text: "收藏", iconName: "bookmark" },
                    { text: "分享", iconName: "share" }] : []
            }
        }
    }
    Text {
        objectName: "listResult"
        Layout.fillWidth: true
        text: list.selectable ? "已选：" + list.selectedIndexes.length + " 项"
            : list.selectionMode === "readOnly" ? "只读列表" : example.result || "点击列表项或使用方向键浏览"
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodyMedium.family
        font.pixelSize: Typography.bodyMedium.pixelSize
        wrapMode: Text.Wrap
    }
    Component {
        id: books
        Text {
            text: "《飞鸟集》  ·  第 2 章\n《小王子》  ·  第 6 章"
            padding: 16
            color: Theme.colors.onSurfaceVariant
            font.family: Typography.bodyMedium.family
            font.pixelSize: Typography.bodyMedium.pixelSize
            wrapMode: Text.Wrap
        }
    }
}
