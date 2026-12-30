pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

ColumnLayout {
    id: root
    required property QtObject settings
    spacing: 18
    function canRelease() {
        return !settings.selectionRequired && !rows.itemAt(0).changed && !rows.itemAt(1).changed;
    }
    Repeater {
        id: rows
        model: ["standard", "connected"]
        delegate: ColumnLayout {
            id: row
            required property string modelData
            readonly property bool connected: modelData === "connected"
            readonly property bool exclusive: root.settings.selectionMode === "single"
                || (connected && root.settings.selectionMode === "default")
            property var selected: connected ? [0] : []
            readonly property bool changed: view.moving || !view.atXBeginning
                || (connected ? selected.length !== 1 || selected[0] !== 0 : selected.length !== 0)
            Layout.fillWidth: true
            onExclusiveChanged: if (exclusive && selected.length > 1) selected = [selected[0]]
            Connections {
                target: root.settings
                function onSelectionRequiredChanged() {
                    if (root.settings.selectionRequired && !row.selected.length) row.selected = [0];
                }
            }
            function choose(index, value) {
                if (value) selected = exclusive ? [index] : selected.concat(index);
                else if (!root.settings.selectionRequired || selected.length > 1)
                    selected = selected.filter(i => i !== index);
            }
            Text {
                text: (row.connected ? "连接按钮组" : "标准按钮组") + (row.exclusive ? " · 单选" : " · 多选") + " · 已选 " + row.selected.length
                color: Theme.colors.onSurface
            }
            Flickable {
                id: view
                objectName: row.modelData + "GroupViewport"
                Layout.fillWidth: true
                Layout.preferredHeight: group.implicitHeight + 40
                contentWidth: Math.max(width, group.implicitWidth + 36)
                contentHeight: height
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                Rectangle { anchors.fill: parent; radius: Appearance.rounding.large; color: Theme.colors.surfaceBright }
                M.ButtonGroup {
                    id: group
                    objectName: row.modelData + "ButtonGroup"
                    readonly property real sizeHint: M.ToggleButtonSize[root.settings.size]
                    anchors.centerIn: parent
                    enabled: root.settings.enabled
                    LayoutMirroring.enabled: root.settings.mirrored
                    horizontalArrangement: row.connected ? M.ButtonGroupDefaults.connectedSpaceBetweenArrangement
                        : ({spacing: M.ButtonGroupDefaults.spacingFor(sizeHint)})
                    Repeater {
                        model: ["日间", "专注", "收藏"]
                        delegate: M.FilledTonalToggleButton {
                            id: button
                            required property int index
                            required property string modelData
                            objectName: row.modelData + "-group-" + index
                            checked: row.selected.includes(index)
                            onCheckedChange: value => row.choose(index, value)
                            buttonSize: group.sizeHint
                            shapes: {
                                if (!row.connected) return root.settings.shape === "square"
                                    ? M.ToggleButtonDefaults.squareShapesFor(buttonSize) : M.ToggleButtonDefaults.shapesFor(buttonSize);
                                const spec = {buttonSize};
                                if (index === 0) return M.ButtonGroupDefaults.connectedLeadingButtonShapes(spec);
                                if (index === 2) return M.ButtonGroupDefaults.connectedTrailingButtonShapes(spec);
                                return M.ButtonGroupDefaults.connectedMiddleButtonShapes(spec);
                            }
                            icon: MaterialSymbol { text: ["light_mode", "center_focus_strong", "favorite"][button.index] }
                            Text { text: button.modelData }
                            onActiveFocusChanged: if (activeFocus) Qt.callLater(reveal)
                            onXChanged: if (activeFocus) Qt.callLater(reveal)
                            onWidthChanged: if (activeFocus) Qt.callLater(reveal)
                            Connections {
                                target: view
                                function onWidthChanged() { if (button.activeFocus) Qt.callLater(button.reveal); }
                            }
                            function reveal() {
                                if (!activeFocus) return;
                                const left = mapToItem(view.contentItem, 0, 0).x - 6;
                                view.contentX = Math.max(0, Math.min(view.contentWidth - view.width,
                                    Math.max(left + width + 12 - view.width, Math.min(view.contentX, left))));
                            }
                        }
                    }
                }
            }
        }
    }
    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: "Tab 移动焦点，空格或回车切换选择。方形外观仅应用到标准组。"
        color: Theme.colors.onSurfaceVariant
    }
}
