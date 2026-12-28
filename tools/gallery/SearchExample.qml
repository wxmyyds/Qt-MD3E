pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

Rectangle {
    id: example
    objectName: "searchPreview"
    required property QtObject settings
    required property var pages
    readonly property bool fullScreen: settings.layout === "fullScreen"
        || (settings.layout === "auto" && Window.width < 600)
    readonly property bool expanded: barState.targetValue === M.SearchBarState.Expanded
    readonly property string keyword: query.text.trim().toLowerCase()
    property bool contained: true
    property bool submitted: false
    property string selection: ""
    property var history: ["按钮", "导航栏", "列表"]
    readonly property var matches: keyword.length === 0
        ? history.map(label => ({ label: label, name: "" }))
        : pages.filter(page => page.label.includes(keyword) || page.name.toLowerCase().includes(keyword))
    readonly property string status: (!keyword ? "搜索历史" : submitted ? "搜索结果" : "搜索建议")
        + " · " + matches.length + " 条"

    implicitHeight: content.implicitHeight + 2 * Appearance.search.margin
    radius: 24
    color: Theme.colors.surfaceContainerLowest
    LayoutMirroring.enabled: settings.rtl
    LayoutMirroring.childrenInherit: true

    function remember(text) {
        history = [text].concat(history.filter(term => term.toLowerCase() !== text.toLowerCase())).slice(0, 5);
    }

    function search(text) {
        query.text = text;
        if (keyword) {
            submitted = true;
            remember(text.trim());
        }
    }

    function select(entry) {
        if (!keyword) {
            search(entry.label);
            return;
        }
        barState.animateToCollapsed();
        query.text = entry.label;
        selection = entry.label + " · " + entry.name;
        remember(entry.label);
    }

    M.SearchBarState { id: barState }
    QtObject {
        id: query
        property string text: ""
        onTextChanged: {
            example.submitted = false;
            example.selection = "";
        }
    }

    ColumnLayout {
        id: content
        anchors.top: parent.top
        anchors.topMargin: Appearance.search.margin
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.max(0, parent.width - 2 * Appearance.search.margin)
        spacing: 16
        M.SearchBar {
            objectName: "currentSearchBar"
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignHCenter
            enabled: example.settings.enabled
            state: barState
            inputField: sharedInput
        }
        Text {
            objectName: "searchSelection"
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            textFormat: Text.PlainText
            text: example.selection ? "已选择：" + example.selection : "试试输入“按钮”或“button”，按回车查看全部结果。"
            color: Theme.colors.onSurface
            font.family: Typography.bodyLarge.family
            font.pixelSize: Typography.bodyLarge.pixelSize
            wrapMode: Text.Wrap
        }
        M.TextButton {
            objectName: "searchStyle"
            Layout.alignment: Qt.AlignHCenter
            enabled: example.settings.enabled
            onClick: () => example.contained = !example.contained
            Text {
                text: (example.fullScreen ? "全屏" : "停靠") + "布局 · "
                    + (example.contained ? "切换至连续式搜索" : "切换至包含式搜索")
            }
        }
    }

    Component {
        id: sharedInput
        M.SearchBarDefaults.InputField {
            id: field
            objectName: "searchInput"
            textFieldState: query
            searchBarState: barState
            enabled: example.settings.enabled
            onSearch: text => example.search(text)
            placeholder: Text { text: "搜索组件" }
            leadingIcon: example.expanded ? backButton : magnifier
            trailingIcon: query.text.length ? clearButton : null
            Component {
                id: magnifier
                Item {
                    implicitWidth: Appearance.search.actionSize
                    implicitHeight: Appearance.search.actionSize
                    MaterialSymbol {
                        anchors.centerIn: parent
                        text: "search"
                        iconSize: Appearance.search.iconSize
                        opacity: field.enabled ? 1 : Appearance.search.disabledOpacity
                        color: Theme.colors.onSurface
                        Accessible.ignored: true
                    }
                }
            }
            Component {
                id: backButton
                M.IconButton {
                    objectName: "searchBack"
                    Accessible.name: "返回"
                    onClick: () => barState.animateToCollapsed()
                    MaterialSymbol { text: example.settings.rtl ? "arrow_forward" : "arrow_back" }
                }
            }
            Component {
                id: clearButton
                M.IconButton {
                    objectName: "searchClear"
                    Accessible.name: "清空搜索内容"
                    MaterialSymbol { text: "close" }
                    onClick: () => {
                        query.text = "";
                        field.forceActiveFocus(Qt.OtherFocusReason);
                    }
                }
            }
        }
    }

    Loader {
        objectName: "searchLayout"
        sourceComponent: example.fullScreen
            ? (example.contained ? fullScreenSearch : fullScreenPlain)
            : (example.contained ? dockedSearch : dockedConnected)
    }
    Component {
        id: fullScreenPlain
        M.ExpandedFullScreenSearchBar {
            state: barState
            inputField: sharedInput
            content: sharedResults
        }
    }
    Component {
        id: dockedConnected
        M.ExpandedDockedSearchBar {
            state: barState
            inputField: sharedInput
            content: sharedResults
        }
    }
    Component {
        id: fullScreenSearch
        M.ExpandedFullScreenContainedSearchBar {
            state: barState
            inputField: sharedInput
            content: sharedResults
        }
    }
    Component {
        id: dockedSearch
        M.ExpandedDockedSearchBarWithGap {
            state: barState
            inputField: sharedInput
            content: sharedResults
        }
    }
    Component {
        id: sharedResults
        Item {
            implicitHeight: statusLabel.implicitHeight + Math.max(1, results.count)
                * (example.keyword ? Appearance.list.twoLineHeight : Appearance.list.oneLineHeight)
            LayoutMirroring.enabled: example.settings.rtl
            LayoutMirroring.childrenInherit: true
            Text {
                id: statusLabel
                objectName: "searchStatus"
                width: parent.width
                padding: 16
                horizontalAlignment: Text.AlignLeft
                text: example.status
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.labelLarge.family
                font.pixelSize: Typography.labelLarge.pixelSize
                readonly property string announcement: example.expanded && barState.currentValue === M.SearchBarState.Expanded
                    ? (example.keyword ? example.keyword + "，" : "") + text : ""
                onAnnouncementChanged: if (announcement) Accessible.announce(announcement)
            }
            ListView {
                id: results
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                objectName: "searchResults"
                anchors.top: statusLabel.bottom
                anchors.bottom: parent.bottom
                width: parent.width
                Accessible.name: example.status
                model: example.matches
                delegate: M.ListItem {
                    id: result
                    required property var modelData
                    width: results.width
                    content: Text { text: result.modelData.label }
                    supportingContent: modelData.name ? description : null
                    leadingContent: MaterialSymbol { text: result.modelData.name ? "search" : "history" }
                    colors: M.ListItemDefaults.colors({ containerColor: "transparent" })
                    onClick: () => example.select(result.modelData)
                    Component { id: description; Text { text: result.modelData.name } }
                }
            }
            Text {
                objectName: "searchEmpty"
                visible: !results.count
                anchors.top: statusLabel.bottom
                width: parent.width
                padding: 16
                horizontalAlignment: Text.AlignLeft
                text: "没有找到匹配的组件，请换个关键词。"
                color: Theme.colors.onSurface
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
                wrapMode: Text.Wrap
            }
        }
    }
}
