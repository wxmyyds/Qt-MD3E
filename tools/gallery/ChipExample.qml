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
    readonly property url portrait: "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAADAAAAAwCAMAAABg3Am1AAAALVBMVEVYYqpcZKmCfqS6opvowJX5y5KMhKJlaqiGgKOwm53VtJfwxZPeuZa+pJtnbKhjJnQFAAAAs0lEQVRIx+2TSQ7CMAxFm+FnctL7H7cLhKB1UtsSrOCt/1M8Zdv+/DDOh4gYvFPmE54kVT7gRTDmNUbCGakqhytC554J3tKBoovIhHgvgPPhF8w9mKdk3oN50/Zbsl+r/T/Yf9z3yaU2ArVasiZe+tuUepHixtNwY3LeYz2snTCD9lUeK+aGo6VA06oG1gzVfIRZ4R6+L0FgG+yC0K/3A4lsq4jVVEWhnoUmCu0skCjQI3gA2HgPpxgO7NQAAAAASUVORK5CYII="
    readonly property bool input: settings.variant === "input"
    readonly property bool removable: input || settings.trailingAction === "remove"
    readonly property bool compact: !input && settings.trailingAction === "menu" && settings.compactMenu
    readonly property bool mark: settings.checked && settings.canShowCheckmark && settings.showCheckmark
    readonly property bool showLeading: mark || settings.withIcon
    readonly property Component trailing: removable ? action : settings.trailingAction !== "menu" ? null
        : compact ? arrow : action
    readonly property string initialCategory: "文件类型"
    property string category: initialCategory
    property bool removed: false
    property bool menuOpen: false
    property var selectedFilters: [0]
    function canRelease() {
        return !removed && !menuOpen && category === initialCategory && people.count === people.names.length
            && selectedFilters.length === 1 && selectedFilters[0] === 0;
    }
    spacing: 14
    LayoutMirroring.enabled: settings.rtl
    LayoutMirroring.childrenInherit: true
    onVisibleChanged: if (!visible) menuOpen = false
    Connections {
        target: example.settings
        function onVariantChanged() { example.removed = false; example.menuOpen = false; }
        function onTrailingActionChanged() { example.removed = false; example.menuOpen = false; }
        function onSingleChanged() { example.selectedFilters = [0]; }
        function onEnabledChanged() { if (!example.settings.enabled) example.menuOpen = false; }
    }

    function activate() {
        if (compact) menuOpen = true;
        else settings.checked = !settings.checked;
    }

    QtObject {
        id: drag
        property bool dragged: true
        property bool hovered: false
        property bool focused: false
        property bool pressed: false
    }
    component Heading: Text {
        color: Theme.colors.onSurface
        font.family: Typography.titleMedium.family
        font.pixelSize: Typography.titleMedium.pixelSize
    }
    Component {
        id: portraitIcon
        Image { source: example.portrait; fillMode: Image.PreserveAspectCrop }
    }
    Component {
        id: caption
        Text { text: example.input ? "林晓" : example.category }
    }
    Component {
        id: leading
        MaterialSymbol { text: example.mark ? "check" : example.input ? "person" : "folder" }
    }
    Component { id: arrow; MaterialSymbol { text: "arrow_drop_down" } }
    Component {
        id: action
        M.IconButton {
            objectName: "chipAction"
            containerSize: Qt.size(M.InputChipDefaults.height, M.InputChipDefaults.height)
            MaterialSymbol {
                text: example.removable ? "close" : "arrow_drop_down"
                iconSize: M.InputChipDefaults.iconSize
            }
            Accessible.name: example.removable ? "移除标签" : "选择文件类型"
            onClick: () => {
                if (example.removable) example.removed = true;
                else example.menuOpen = true;
            }
        }
    }
    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        color: Theme.colors.onSurfaceVariant
        text: example.compact ? "点击整个标签打开菜单。" : example.removable
            ? "点击标签切换选中状态，点击末尾图标或按 Delete 移除。"
            : example.settings.trailingAction === "menu" ? "点击标签切换筛选，点击末尾图标选择文件类型。" : "点击标签切换筛选。"
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 112
        radius: 24
        color: example.backdrop
        gradient: !example.input && example.settings.elevated ? scenery : null
        Gradient {
            id: scenery
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Theme.colors.primaryContainer }
            GradientStop { position: 1; color: Theme.colors.tertiaryContainer }
        }
        Loader {
            id: preview
            anchors.centerIn: parent
            enabled: example.settings.enabled
            visible: !example.removed
            sourceComponent: example.input ? inputChip : example.settings.elevated ? elevatedChip : filterChip
            M.DropdownMenu {
                objectName: "chipMenu"
                expanded: example.menuOpen
                onDismissRequest: () => example.menuOpen = false
                Repeater {
                    id: categories
                    model: ["文档", "电子表格", "演示文稿"]
                    delegate: M.SelectableDropdownMenuItem {
                        id: menuItem
                        required property string modelData
                        required property int index
                        objectName: "chipMenuItem-" + index
                        text: Text { text: menuItem.modelData }
                        shapes: M.MenuDefaults.itemShape(index, categories.count)
                        selectedLeadingIcon: MaterialSymbol { text: "check" }
                        selected: example.category === modelData
                        onClick: () => {
                            example.category = modelData;
                            example.settings.checked = true;
                            example.menuOpen = false;
                        }
                    }
                }
            }
        }
        Component {
            id: filterChip
            M.FilterChip {
                objectName: "currentChip"
                selected: example.settings.checked
                onClick: example.activate
                label: caption
                leadingIcon: example.showLeading ? leading : null
                trailingIcon: example.trailing
                interactionSource: example.settings.dragged ? drag : null
                Keys.onDeletePressed: if (example.removable) example.removed = true
            }
        }
        Component {
            id: elevatedChip
            M.ElevatedFilterChip {
                objectName: "currentChip"
                selected: example.settings.checked
                onClick: example.activate
                label: caption
                leadingIcon: example.showLeading ? leading : null
                trailingIcon: example.trailing
                interactionSource: example.settings.dragged ? drag : null
                Keys.onDeletePressed: if (example.removable) example.removed = true
            }
        }
        Component {
            id: inputChip
            M.InputChip {
                objectName: "currentChip"
                selected: example.settings.checked
                onClick: example.activate
                label: caption
                leadingIcon: example.showLeading ? leading : null
                trailingIcon: example.trailing
                interactionSource: example.settings.dragged ? drag : null
                Keys.onDeletePressed: if (example.removable) example.removed = true
                avatar: example.settings.avatar && !example.mark ? portraitIcon : null
            }
        }
        M.FilledTonalButton {
            objectName: "chipRestore"
            visible: example.removed
            anchors.centerIn: parent
            onClick: () => {
                example.removed = false;
                preview.item.forceActiveFocus(Qt.TabFocusReason);
            }
            Text { text: "恢复标签" }
        }
    }
    Heading { text: example.settings.single ? "筛选内容 · 单选" : "筛选内容 · 多选" }
    Flow {
        Layout.fillWidth: true
        spacing: 8
        Repeater {
            model: ["照片", "视频", "音频", "文档", "收藏", "已共享"]
            delegate: M.FilterChip {
                id: filter
                required property string modelData
                required property int index
                objectName: "filterChip-" + index
                label: Text { text: filter.modelData }
                selected: example.selectedFilters.includes(index)
                Accessible.role: example.settings.single ? Accessible.RadioButton : Accessible.CheckBox
                onClick: () => {
                    example.selectedFilters = example.settings.single ? [index] : selected
                        ? example.selectedFilters.filter(i => i !== index) : example.selectedFilters.concat(index);
                }
            }
        }
    }
    RowLayout {
        Layout.fillWidth: true
        Heading { text: "收件人"; Layout.fillWidth: true }
        M.TextButton {
            objectName: "chipReset"
            minContainerHeight: M.ButtonDefaults.extraSmallContainerHeight
            shapes: M.ButtonDefaults.shapesFor(minContainerHeight)
            enabled: people.count < people.names.length
            onClick: () => people.reset()
            Text { text: "恢复收件人" }
        }
    }
    ListModel {
        id: people
        readonly property var names: ["林晓", "陈青", "徐宁", "刘洋"]
        function reset() {
            clear();
            for (const name of names)
                append({ personName: name });
        }
        Component.onCompleted: reset()
    }
    Flow {
        Layout.fillWidth: true
        spacing: 8
        Repeater {
            model: people
            delegate: M.InputChip {
                id: recipient
                required property string personName
                required property int index
                objectName: "recipient-" + index
                label: Text { text: recipient.personName }
                avatar: portraitIcon
                selected: false
                onClick: () => people.remove(index)
                Keys.onDeletePressed: people.remove(index)
                trailingIcon: MaterialSymbol { text: "close" }
                Accessible.name: "移除" + personName
            }
        }
    }
}
