pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    property string result: ""
    readonly property string mode: settings.selectionMode
    readonly property bool segmented: settings.variant === "segmented"
    property bool expanded: false
    property var selectedIndexes: []
    readonly property var entries: [
        { title: "阅读计划", detail: "本周的书单与笔记", icon: "folder" },
        { title: "山间来信", detail: "林晓 · 今天 10:30", avatar: "林" },
        { title: "稍后阅读", icon: "bookmarks" },
        { title: "城市漫步", detail: "沿着河边的小路，重新认识熟悉的街区。", icon: "map" },
        { title: "归档", icon: "archive" }
    ]
    spacing: 16
    onModeChanged: {
        selectedIndexes = [];
        result = "";
        expanded = false;
    }
    Connections {
        target: example.settings
        function onExpandableChanged() { example.expanded = false; }
        function onLongListChanged() { example.selectedIndexes = []; }
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 400
        radius: 24
        color: example.backdrop
        ListView {
            id: list
            objectName: "currentList"
            anchors.fill: parent
            anchors.margins: 16
            clip: true
            Accessible.name: "阅读列表"
            LayoutMirroring.enabled: example.settings.rtl
            LayoutMirroring.childrenInherit: true
            model: example.settings.longList ? 200 : example.entries.length
            spacing: example.segmented ? M.ListItemDefaults.segmentedGap : 0
            delegate: FocusScope {
                id: row
                required property int index
                width: list.width
                implicitHeight: body.implicitHeight
                readonly property var entry: example.entries[index % example.entries.length]
                readonly property bool selected: example.selectedIndexes.includes(index)
                readonly property bool expandable: index === 0 && example.settings.expandable && example.mode === "singleAction"
                readonly property Component trailing: example.mode === "multiAction" ? actions : expandable ? expandIcon
                    : example.mode === "multiSelect" ? check : example.mode === "singleSelect" ? radio : index === 2 ? count : null

                function activate() {
                    list.currentIndex = index;
                    if (example.mode === "singleSelect") example.selectedIndexes = [index];
                    else if (expandable) example.expanded = !example.expanded;
                    else example.result = "已操作：" + entry.title;
                }
                function toggle(value) {
                    list.currentIndex = index;
                    example.selectedIndexes = value ? example.selectedIndexes.concat(index)
                        : example.selectedIndexes.filter(i => i !== index);
                }
                QtObject {
                    id: dragState
                    property bool hovered: false
                    property bool focused: false
                    property bool pressed: false
                    readonly property bool dragged: example.settings.dragged && row.index === 1
                }
                Column {
                    id: body
                    width: parent.width
                    Loader {
                        width: row.width
                        focus: true
                        sourceComponent: example.segmented ? segmentedRow : standardRow
                        Component {
                            id: standardRow
                            M.ListItem {
                                objectName: "readingItem-" + row.index
                                focus: example.mode !== "readOnly" && enabled
                                enabled: !example.settings.disabled || row.index !== 2
                                content: title
                                supportingContent: row.entry.detail ? detail : null
                                overlineContent: row.index === 3 ? overline : null
                                leadingContent: row.entry.avatar ? avatar : leading
                                trailingContent: row.trailing
                                selected: example.mode === "singleSelect" ? row.selected : undefined
                                checked: example.mode === "multiSelect" ? row.selected : undefined
                                onClick: example.mode === "readOnly" || example.mode === "multiSelect" ? null : row.activate
                                onCheckedChange: example.mode === "multiSelect" ? row.toggle : null
                                interactionSource: dragState
                            }
                        }
                        Component {
                            id: segmentedRow
                            M.SegmentedListItem {
                                shapes: M.ListItemDefaults.segmentedShapes(row.index, list.count)
                                objectName: "readingItem-" + row.index
                                focus: example.mode !== "readOnly" && enabled
                                enabled: !example.settings.disabled || row.index !== 2
                                content: title
                                supportingContent: row.entry.detail ? detail : null
                                overlineContent: row.index === 3 ? overline : null
                                leadingContent: row.entry.avatar ? avatar : leading
                                trailingContent: row.trailing
                                selected: example.mode === "singleSelect" ? row.selected : undefined
                                checked: example.mode === "multiSelect" ? row.selected : undefined
                                onClick: example.mode === "readOnly" || example.mode === "multiSelect" ? null : row.activate
                                onCheckedChange: example.mode === "multiSelect" ? row.toggle : null
                                interactionSource: dragState
                            }
                        }
                    }
                    Text {
                        objectName: "readingPlan"
                        visible: row.expandable && example.expanded
                        width: parent.width
                        text: "《飞鸟集》  ·  第 2 章\n《小王子》  ·  第 6 章"
                        padding: 16
                        color: Theme.colors.onSurfaceVariant
                        font.family: Typography.bodyMedium.family
                        font.pixelSize: Typography.bodyMedium.pixelSize
                        wrapMode: Text.Wrap
                    }
                    M.HorizontalDivider {
                        objectName: "readingDivider"
                        visible: !example.segmented && example.settings.dividers && row.index < list.count - 1
                    }
                }
                Component {
                    id: title
                    Text {
                        objectName: "listLabel"
                        text: row.entry.title + (example.settings.longList ? " " + (row.index + 1) : "")
                    }
                }
                Component { id: detail; Text { text: row.entry.detail } }
                Component { id: overline; Text { text: "推荐" } }
                Component { id: leading; MaterialSymbol { text: row.entry.icon } }
                Component {
                    id: avatar
                    Rectangle {
                        width: 40; height: 40; radius: width / 2
                        color: Theme.colors.primaryContainer
                        Text {
                            anchors.centerIn: parent
                            text: row.entry.avatar
                            color: Theme.colors.onPrimaryContainer
                            font.family: Typography.titleMedium.family
                            font.pixelSize: Typography.titleMedium.pixelSize
                        }
                    }
                }
                Component { id: expandIcon; MaterialSymbol { text: example.expanded ? "expand_less" : "expand_more" } }
                Component { id: count; Text { text: "12" } }
                Component { id: check; M.Checkbox { checked: row.selected; onCheckedChange: null } }
                Component { id: radio; M.RadioButton { selected: row.selected; onClick: null } }
                Component {
                    id: actions
                    Row {
                        M.IconButton {
                            objectName: "listAction0"
                            Accessible.name: "收藏" + row.entry.title
                            onClick: () => example.result = "收藏：" + row.entry.title
                            MaterialSymbol { text: "bookmark" }
                        }
                        M.IconButton {
                            objectName: "listAction1"
                            Accessible.name: "分享" + row.entry.title
                            onClick: () => example.result = "分享：" + row.entry.title
                            MaterialSymbol { text: "share" }
                        }
                    }
                }
            }
        }
    }
    Text {
        objectName: "listResult"
        Layout.fillWidth: true
        text: example.mode === "singleSelect" || example.mode === "multiSelect" ? "已选：" + example.selectedIndexes.length + " 项"
            : example.mode === "readOnly" ? "只读列表" : example.result || "点击列表项或使用方向键浏览"
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodyMedium.family
        font.pixelSize: Typography.bodyMedium.pixelSize
        wrapMode: Text.Wrap
    }
}
