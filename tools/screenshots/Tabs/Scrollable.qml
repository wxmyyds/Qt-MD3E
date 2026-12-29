pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Item {
    id: scene
    width: 452
    height: 156
    component Events: Repeater {
        id: events
        required property Item row
        model: ["全部", "艺术展览", "音乐现场", "公开讲座", "手作工坊", "电影放映"]
        M.Tab {
            id: tab
            required property string modelData
            required property int index
            selected: events.row.selectedTabIndex === index
            onClick: () => events.row.selectedTabIndex = index
            text: Text { text: tab.modelData }
        }
    }
    Column {
        x: 20
        y: 20
        width: scene.width - 40
        spacing: 20
        M.PrimaryScrollableTabRow {
            id: mainRow
            width: parent.width
            selectedTabIndex: 0
            Events { row: mainRow }
        }
        M.SecondaryScrollableTabRow {
            id: sectionRow
            width: parent.width
            selectedTabIndex: 5
            Events { row: sectionRow }
        }
    }
}
