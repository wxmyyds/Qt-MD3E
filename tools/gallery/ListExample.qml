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
    readonly property bool canExpand: settings.expandable && mode === "singleAction"
    readonly property int groupStart: canExpand ? 1 : 0
    readonly property int entryCount: settings.longList ? 200 : entries.length
    property bool expanded: false
    property var selectedIndexes: []
    function canRelease() {
        return !result && !expanded && !motion.running && !selectedIndexes.length
            && list.currentIndex <= 0 && list.atYBeginning && !list.moving;
    }
    readonly property var books: [
        { title: "飞鸟集", detail: "第 2 章", icon: "menu_book" },
        { title: "小王子", detail: "第 6 章", icon: "menu_book" }
    ]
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
    }
    onCanExpandChanged: if (!canExpand) {
        expanded = false;
        motion.finish();
    }
    onExpandedChanged: if (canExpand) motion.start()
    onEntryCountChanged: selectedIndexes = []

    // Exact unit-mass spring step. A new target changes neither the current
    // position nor the velocity, including when the user reverses mid-flight.
    FrameAnimation {
        id: motion
        objectName: "readingExpansionMotion"
        property real progress: 0
        property real velocity: 0
        readonly property real stiffness: Appearance.fastSpatial.stiffness
        readonly property real damping: Appearance.fastSpatial.dampingRatio * Math.sqrt(stiffness)
        readonly property real frequency: Math.sqrt(Math.max(0, stiffness - damping * damping))

        function finish() {
            stop();
            velocity = 0;
            progress = example.expanded ? 1 : 0;
        }
        onTriggered: advance(frameTime)
        function advance(t) {
            const goal = example.expanded ? 1 : 0;
            const x = progress - goal;
            const c = Math.cos(frequency * t);
            const s = frequency ? Math.sin(frequency * t) / frequency : t;
            const decay = Math.exp(-damping * t);
            const offset = decay * (x * c + (velocity + damping * x) * s);
            velocity = decay * (velocity * c - (damping * velocity + stiffness * x) * s);
            // Stop at the closed edge or once the remaining motion is subpixel.
            if ((!example.expanded && offset <= 0) || (Math.abs(offset) < 0.001 && Math.abs(velocity) < 0.03))
                finish();
            else
                progress = goal + offset;
        }
    }

    component ReadingRow: FocusScope {
        id: row
        required property int entryIndex
        property int bookIndex: -1
        readonly property bool book: bookIndex >= 0
        readonly property var entry: book ? example.books[bookIndex] : example.entries[entryIndex % example.entries.length]
        readonly property bool selected: example.selectedIndexes.includes(entryIndex)
        readonly property var clickAction: example.mode === "readOnly" || example.mode === "multiSelect"
            || (book && !example.expanded) ? null : () => row.activate()
        readonly property bool expandable: !book && entryIndex === 0 && example.canExpand
        readonly property string description: expandable
            ? entry.detail + (example.expanded ? "，已展开" : "，已收起") : ""
        readonly property string itemName: book ? "readingBook-" + bookIndex : "readingItem-" + entryIndex
        readonly property int planSize: book || (expandable && example.expanded) ? example.books.length + 1 : 1
        readonly property Component trailing: example.mode === "multiAction" ? actions : expandable ? expandIcon
            : example.mode === "multiSelect" ? check : example.mode === "singleSelect" ? radio : entryIndex === 2 ? count : null

        implicitWidth: list.width
        implicitHeight: body.implicitHeight

        // Within the expandable entry, let the arrow keys reach each book.
        // Other moves, including Down from the last book, belong to ListView.
        Keys.onPressed: event => {
            if (!example.expanded || (event.key !== Qt.Key_Up && event.key !== Qt.Key_Down)) return;
            const up = event.key === Qt.Key_Up;
            let next = bookIndex + (up ? -1 : 1);
            if (entryIndex === 1 && up) {
                list.currentIndex = 0;
                next = example.books.length - 1;
            } else if (entryIndex !== 0 || next < -1 || next >= example.books.length) {
                return;
            }
            list.currentItem.focusPart(next, up ? Qt.BacktabFocusReason : Qt.TabFocusReason);
            event.accepted = true;
        }

        function activate() {
            list.currentIndex = entryIndex;
            if (example.mode === "singleSelect") example.selectedIndexes = [entryIndex];
            else if (expandable) example.expanded = !example.expanded;
            else example.result = "已操作：" + entry.title;
        }
        function toggle(value) {
            list.currentIndex = entryIndex;
            example.selectedIndexes = value ? example.selectedIndexes.concat(entryIndex)
                : example.selectedIndexes.filter(i => i !== entryIndex);
        }
        QtObject {
            id: dragState
            property bool hovered: false
            property bool focused: false
            property bool pressed: false
            readonly property bool dragged: example.settings.dragged && row.entryIndex === 1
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
                        objectName: row.itemName
                        Accessible.description: row.description
                        Binding on shapes {
                            when: row.expandable || row.book
                            value: M.ListItemDefaults.segmentedShapes(row.bookIndex + 1, row.planSize,
                                M.ListItemDefaults.shapes({ shape: 0 }))
                        }
                        focus: example.mode !== "readOnly" && enabled
                        enabled: !example.settings.disabled || row.entryIndex !== 2
                        content: title
                        supportingContent: row.entry.detail ? detail : null
                        overlineContent: row.entryIndex === 3 ? overline : null
                        leadingContent: row.entry.avatar ? avatar : leading
                        trailingContent: row.trailing
                        selected: example.mode === "singleSelect" ? row.selected : undefined
                        checked: example.mode === "multiSelect" ? row.selected : undefined
                        onClick: row.clickAction
                        onCheckedChange: example.mode === "multiSelect" ? row.toggle : null
                        interactionSource: dragState
                    }
                }
                Component {
                    id: segmentedRow
                    M.SegmentedListItem {
                        shapes: row.expandable || row.book
                            ? M.ListItemDefaults.segmentedShapes(row.bookIndex + 1, row.planSize)
                            : M.ListItemDefaults.segmentedShapes(row.entryIndex - example.groupStart, example.entryCount - example.groupStart)
                        objectName: row.itemName
                        Accessible.description: row.description
                        focus: example.mode !== "readOnly" && enabled
                        enabled: !example.settings.disabled || row.entryIndex !== 2
                        content: title
                        supportingContent: row.entry.detail ? detail : null
                        overlineContent: row.entryIndex === 3 ? overline : null
                        leadingContent: row.entry.avatar ? avatar : leading
                        trailingContent: row.trailing
                        selected: example.mode === "singleSelect" ? row.selected : undefined
                        checked: example.mode === "multiSelect" ? row.selected : undefined
                        onClick: row.clickAction
                        onCheckedChange: example.mode === "multiSelect" ? row.toggle : null
                        interactionSource: dragState
                    }
                }
            }
            M.HorizontalDivider {
                objectName: "readingDivider"
                visible: !example.segmented && example.settings.dividers && row.entryIndex < list.count - 1
            }
        }
        Component {
            id: title
            Text {
                objectName: "listLabel"
                text: row.entry.title + (example.settings.longList && !row.book ? " " + (row.entryIndex + 1) : "")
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
        Component {
            id: expandIcon
            Rectangle {
                objectName: "readingExpandIndicator"
                implicitWidth: Appearance.iconButton.sizes.extraSmall.height
                implicitHeight: implicitWidth
                radius: width / 2
                color: example.expanded ? Theme.colors.surfaceContainer : Appearance.list.containerColor
                MaterialSymbol {
                    anchors.centerIn: parent
                    text: example.expanded ? "expand_less" : "expand_more"
                    iconSize: Appearance.list.iconSize
                    color: Appearance.list.labelColor
                }
            }
        }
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
            model: example.entryCount
            spacing: example.segmented ? M.ListItemDefaults.segmentedGap : 0
            delegate: FocusScope {
                id: group
                required property int index
                width: list.width
                implicitHeight: header.height + viewport.height

                function focusPart(part, reason) {
                    const target = part < 0 ? header : bookRows.itemAt(part);
                    target.forceActiveFocus(reason);
                }
                ReadingRow {
                    id: header
                    entryIndex: group.index
                    focus: true
                    onExpandableChanged: if (!expandable) focus = true
                }
                // A single bottom-aligned column moves behind one clip edge.
                // Allow the viewport to overshoot without resizing any book.
                Item {
                    id: viewport
                    objectName: "readingPlan-" + group.index
                    y: header.height
                    width: parent.width
                    height: header.expandable ? Math.max(0, Math.round(bookColumn.implicitHeight * motion.progress)) : 0
                    clip: true
                    visible: height > 0
                    Column {
                        id: bookColumn
                        width: parent.width
                        anchors.bottom: parent.bottom
                        spacing: list.spacing
                        topPadding: bookRows.count ? spacing : 0
                        Repeater {
                            id: bookRows
                            model: header.expandable && (example.expanded || motion.running) ? example.books.length : 0
                            delegate: ReadingRow {
                                required property int index
                                entryIndex: group.index
                                bookIndex: index
                            }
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
