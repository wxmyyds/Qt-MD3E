pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

ColumnLayout {
    id: root
    required property QtObject settings
    spacing: 16
    function canRelease() { return !plain.state.isVisible && !rich.state.isVisible; }
    onVisibleChanged: if (!visible) rich.state.dismiss()
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 300
        radius: Appearance.rounding.large
        color: Theme.colors.surfaceBright
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 64
            spacing: 32
            M.TooltipBox {
                id: plain
                tooltip: M.PlainTooltip { Text { objectName: "plainTooltipText"; text: "格式设置" } }
                M.FilledTonalIconButton {
                    objectName: "plainTooltipAnchor"
                    Accessible.name: "格式设置"
                    onClick: () => root.settings.result = "格式设置"
                    MaterialSymbol { text: "tune" }
                }
            }
            M.TooltipBox {
                id: rich
                objectName: "richTooltipBox"
                state: M.TooltipState { isPersistent: true }
                positioning: M.TooltipAnchorPosition.Below
                focusable: true
                hasAction: root.settings.actions > 0
                tooltip: M.RichTooltip {
                    objectName: "richTooltipPreview"
                    title: root.settings.showHeadline ? heading : null
                    text: Text { text: "选中文字后，可调整字号、颜色和对齐方式。" }
                    action: root.settings.actions > 0 ? actions : null
                }
                M.Button {
                    objectName: "richTooltipAnchor"
                    onClick: () => rich.state.isVisible ? rich.state.dismiss() : rich.state.show()
                    Text { text: rich.state.isVisible ? "隐藏说明" : "显示说明" }
                }
            }
        }
    }
    Component { id: heading; Text { objectName: "tooltipHeadline"; text: "快速编辑" } }
    Component {
        id: actions
        Row {
            M.TextButton {
                objectName: "tooltipLearn"
                onClick: () => { root.settings.result = "了解更多"; rich.state.dismiss(); }
                Text { text: "了解更多" }
            }
            M.TextButton {
                objectName: "tooltipClose"
                visible: root.settings.actions > 1
                onClick: () => { root.settings.result = "关闭"; rich.state.dismiss(); }
                Text { text: "关闭" }
            }
        }
    }
    Text { objectName: "tooltipActionStatus"; text: root.settings.result; color: Theme.colors.onSurface }
}
