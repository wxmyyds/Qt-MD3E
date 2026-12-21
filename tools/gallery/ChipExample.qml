import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    readonly property url portrait: "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADAAAAAwCAMAAABg3Am1AAAALVBMVEVYYqpcZKmCfqS6opvowJX5y5KMhKJlaqiGgKOwm53VtJfwxZPeuZa+pJtnbKhjJnQFAAAAs0lEQVRIx+2TSQ7CMAxFm+FnctL7H7cLhKB1UtsSrOCt/1M8Zdv+/DDOh4gYvFPmE54kVT7gRTDmNUbCGakqhytC554J3tKBoovIhHgvgPPhF8w9mKdk3oN50/Zbsl+r/T/Yf9z3yaU2ArVasiZe+tuUepHixtNwY3LeYz2snTCD9lUeK+aGo6VA06oG1gzVfIRZ4R6+L0FgG+yC0K/3A4lsq4jVVEWhnoUmCu0skCjQI3gA2HgPpxgO7NQAAAAASUVORK5CYII="
    property string category: "文件类型"
    property bool removed: false
    spacing: 14
    onVisibleChanged: if (!visible) options.close()
    Connections {
        target: example.settings
        function onVariantChanged() { example.removed = false; options.close(); }
        function onTrailingActionChanged() { example.removed = false; options.close(); }
    }
    component Heading: Text {
        color: Theme.colors.onSurface
        font.family: Typography.titleMedium.family
        font.pixelSize: Typography.titleMedium.pixelSize
    }
    Heading {
        text: "Chips 标签"
        font.family: Typography.headlineSmall.family
        font.pixelSize: Typography.headlineSmall.pixelSize
    }
    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        color: Theme.colors.onSurfaceVariant
        text: current.input ? "点击标签选中联系人，点击末尾的关闭图标移除。"
            : current.compactMenu ? "点击整个标签打开菜单。" : "点击标签切换筛选，末尾图标可单独操作。"
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 112
        radius: 24
        color: example.backdrop
        gradient: current.elevated ? scenery : null
        Gradient {
            id: scenery
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Theme.colors.primaryContainer }
            GradientStop { position: 1; color: Theme.colors.tertiaryContainer }
        }
        M.Chip {
            id: current
            objectName: "currentChip"
            anchors.centerIn: parent
            visible: valid && !example.removed
            variant: example.settings.variant
            text: input ? "林晓" : example.category
            iconName: example.settings.withIcon && !hasAvatar ? (input ? "person" : "folder") : ""
            avatarSource: input && example.settings.avatar ? example.portrait : ""
            checked: example.settings.checked
            showCheckmark: example.settings.showCheckmark
            elevated: !input && example.settings.elevated
            enabled: example.settings.enabled
            dragged: example.settings.dragged
            trailingAction: input ? "remove" : example.settings.trailingAction
            trailingText: trailingAction === "menu" ? "选择文件类型" : "移除" + text
            compactMenu: trailingAction === "menu" && example.settings.compactMenu
            LayoutMirroring.enabled: example.settings.rtl
            onToggled: example.settings.checked = checked
            onMenuRequested: options.open()
            onRemoveRequested: example.removed = true
        }
        M.Menu {
            id: options
            objectName: "chipMenu"
            target: current
            Accessible.name: "文件类型"
            selectionMode: "single"
            items: [{text: "文档"}, {text: "电子表格"}, {text: "演示文稿"}]
            onTriggered: path => {
                example.category = items[path[0]].text;
                example.settings.checked = true;
            }
        }
        M.Button {
            objectName: "chipRestore"
            visible: example.removed
            anchors.centerIn: parent
            text: "恢复标签"
            variant: "tonal"
            onClicked: example.removed = false
        }
    }
    Heading { text: example.settings.single ? "筛选内容 · 单选" : "筛选内容 · 多选" }
    Flow {
        Layout.fillWidth: true
        spacing: 8
        LayoutMirroring.enabled: example.settings.rtl
        LayoutMirroring.childrenInherit: true
        Repeater {
            model: ["照片", "视频", "音频", "文档", "收藏", "已共享"]
            delegate: M.Chip {
                required property string modelData
                required property int index
                objectName: "filterChip-" + index
                text: modelData
                autoExclusive: example.settings.single
                checked: index === 0
                onAutoExclusiveChanged: checked = index === 0
            }
        }
    }
    RowLayout {
        Layout.fillWidth: true
        Heading { text: "收件人"; Layout.fillWidth: true }
        M.Button {
            objectName: "chipReset"
            text: "恢复收件人"
            size: "extraSmall"
            variant: "text"
            enabled: people.count < people.names.length
            onClicked: people.reset()
        }
    }
    ListModel {
        id: people
        readonly property var names: ["林晓", "陈青", "徐宁", "刘洋"]
        function reset() {
            clear();
            for (const name of names)
                append({label: name});
        }
        Component.onCompleted: reset()
    }
    Flow {
        Layout.fillWidth: true
        spacing: 8
        LayoutMirroring.enabled: example.settings.rtl
        LayoutMirroring.childrenInherit: true
        Repeater {
            model: people
            delegate: M.Chip {
                required property string label
                required property int index
                objectName: "recipient-" + index
                text: label
                variant: "input"
                trailingText: "移除" + text
                avatarSource: example.portrait
                onRemoveRequested: people.remove(index)
            }
        }
    }
}
