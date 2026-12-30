pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

ColumnLayout {
    id: root
    required property QtObject settings
    property bool open: false
    function canRelease() { return !menu.openedOnce && view.atXBeginning && !view.moving; }
    readonly property real sizeHint: M.SplitButtonDefaults[settings.size + "ContainerHeight"]
    spacing: 16
    onVisibleChanged: if (!visible) open = false
    Connections {
        target: root.settings
        function onEnabledChanged() { root.open = false; }
    }
    function send() { settings.result = "主操作 · 发送 × " + (++settings.clicks); }
    function reveal(button) {
        if (!button.activeFocus) return;
        const left = button.mapToItem(view.contentItem, 0, 0).x - 6;
        view.contentX = Math.max(0, Math.min(view.contentWidth - view.width,
            Math.max(left + button.width + 12 - view.width, Math.min(left, view.contentX))));
    }
    Flickable {
        id: view
        objectName: "splitViewport"
        Layout.fillWidth: true
        Layout.preferredHeight: split.implicitHeight + 64
        contentWidth: Math.max(width, split.implicitWidth + 16)
        contentHeight: height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Rectangle { anchors.fill: parent; radius: Appearance.rounding.large; color: Theme.colors.surfaceBright }
        Item {
            anchors.centerIn: parent
            implicitWidth: split.implicitWidth
            implicitHeight: split.implicitHeight
            LayoutMirroring.enabled: root.settings.rtl
            LayoutMirroring.childrenInherit: true
            M.SplitButtonLayout {
                id: split
                objectName: "currentSplitButton"
                enabled: root.settings.enabled
                leadingButton: ({filled: lead, tonal: leadTonal, outlined: leadOutlined, elevated: leadElevated})[root.settings.variant]
                trailingButton: ({filled: tail, tonal: tailTonal, outlined: tailOutlined, elevated: tailElevated})[root.settings.variant]
            }
            ExampleMenu {
                id: menu
                objectName: "splitMenu"
                expanded: root.open
                mode: root.settings.selectionMode
                entries: root.settings.items
                vibrant: root.settings.menuVariant === "vibrant"
                onDismissRequest: () => root.open = false
                onPicked: label => root.settings.result = "菜单 · " + label
            }
        }
    }
    Text {
        objectName: "splitStatus"
        Layout.fillWidth: true
        text: root.settings.result + (view.contentWidth > view.width ? "\n可横向滚动查看完整按钮" : "")
        wrapMode: Text.Wrap
        color: Theme.colors.onSurfaceVariant
    }
    Component {
        id: lead
        M.SplitButtonDefaults.LeadingButton {
            objectName: "splitLeading"
            minContainerHeight: root.sizeHint
            onActiveFocusChanged: if (activeFocus) root.reveal(this)
            Accessible.name: "发送"
            onClick: root.send
            MaterialSymbol { visible: root.settings.content !== "text"; text: "send" }
            Text { visible: root.settings.content !== "icon"; text: "发送" }
        }
    }
    Component {
        id: tail
        M.SplitButtonDefaults.TrailingButton {
            objectName: "splitTrailing"
            minContainerHeight: root.sizeHint
            onActiveFocusChanged: if (activeFocus) root.reveal(this)
            Accessible.name: "更多发送选项"
            checked: root.open
            onCheckedChange: value => root.open = value
            MaterialSymbol { text: "keyboard_arrow_down"; rotation: root.open ? 180 : 0 }
        }
    }
    Component {
        id: leadTonal
        M.SplitButtonDefaults.TonalLeadingButton {
            objectName: "splitLeading"
            minContainerHeight: root.sizeHint
            onActiveFocusChanged: if (activeFocus) root.reveal(this)
            Accessible.name: "发送"
            onClick: root.send
            MaterialSymbol { visible: root.settings.content !== "text"; text: "send" }
            Text { visible: root.settings.content !== "icon"; text: "发送" }
        }
    }
    Component {
        id: tailTonal
        M.SplitButtonDefaults.TonalTrailingButton {
            objectName: "splitTrailing"
            minContainerHeight: root.sizeHint
            onActiveFocusChanged: if (activeFocus) root.reveal(this)
            Accessible.name: "更多发送选项"
            checked: root.open
            onCheckedChange: value => root.open = value
            MaterialSymbol { text: "keyboard_arrow_down"; rotation: root.open ? 180 : 0 }
        }
    }
    Component {
        id: leadOutlined
        M.SplitButtonDefaults.OutlinedLeadingButton {
            objectName: "splitLeading"
            minContainerHeight: root.sizeHint
            onActiveFocusChanged: if (activeFocus) root.reveal(this)
            Accessible.name: "发送"
            onClick: root.send
            MaterialSymbol { visible: root.settings.content !== "text"; text: "send" }
            Text { visible: root.settings.content !== "icon"; text: "发送" }
        }
    }
    Component {
        id: tailOutlined
        M.SplitButtonDefaults.OutlinedTrailingButton {
            objectName: "splitTrailing"
            minContainerHeight: root.sizeHint
            onActiveFocusChanged: if (activeFocus) root.reveal(this)
            Accessible.name: "更多发送选项"
            checked: root.open
            onCheckedChange: value => root.open = value
            MaterialSymbol { text: "keyboard_arrow_down"; rotation: root.open ? 180 : 0 }
        }
    }
    Component {
        id: leadElevated
        M.SplitButtonDefaults.ElevatedLeadingButton {
            objectName: "splitLeading"
            minContainerHeight: root.sizeHint
            onActiveFocusChanged: if (activeFocus) root.reveal(this)
            Accessible.name: "发送"
            onClick: root.send
            MaterialSymbol { visible: root.settings.content !== "text"; text: "send" }
            Text { visible: root.settings.content !== "icon"; text: "发送" }
        }
    }
    Component {
        id: tailElevated
        M.SplitButtonDefaults.ElevatedTrailingButton {
            objectName: "splitTrailing"
            minContainerHeight: root.sizeHint
            onActiveFocusChanged: if (activeFocus) root.reveal(this)
            Accessible.name: "更多发送选项"
            checked: root.open
            onCheckedChange: value => root.open = value
            MaterialSymbol { text: "keyboard_arrow_down"; rotation: root.open ? 180 : 0 }
        }
    }
}
