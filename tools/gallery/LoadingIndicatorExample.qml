pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    readonly property QtObject spec: Appearance.loadingIndicator
    readonly property var sizes: [24, 48, 96, 144]
    readonly property real selectedSize: sizes[settings.sizeIndex] ?? spec.containerSize
    readonly property real progress: settings.determinate ? settings.progress : NaN
    readonly property bool showIndicator: settings.determinate || (settings.running && !delay.running)
    property bool actionBusy: false
    function canRelease() { return !actionBusy; }
    spacing: 16

    Timer {
        id: delay
        running: example.visible && example.settings.running && example.settings.delayed && !example.settings.determinate
        interval: example.settings.delayMs
    }
    Timer {
        id: actionDelay
        running: example.actionBusy
        interval: 200
    }
    Timer {
        id: actionTimer
        interval: 1500
        onTriggered: example.actionBusy = false
    }

    Text {
        objectName: "loadingSummary"
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: (example.settings.contained ? "带容器（Contained）" : "默认（Default）")
            + " · " + (example.settings.determinate
                ? "进度驱动 " + Math.round(example.progress * 100) + "%"
                : (!example.settings.running ? "已停止"
                    : delay.running ? "等待延迟显示（" + example.settings.delayMs + " ms）" : "循环形变中"))
            + " · " + example.selectedSize + " dp"
        color: Theme.colors.onSurface
        font.family: Typography.bodyLarge.family
        font.pixelSize: Typography.bodyLarge.pixelSize
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: Math.max(176, example.selectedSize + 64)
        radius: 24
        color: example.backdrop
        LayoutMirroring.enabled: example.settings.rtl
        LayoutMirroring.childrenInherit: true

        Loader {
            anchors.centerIn: parent
            width: example.selectedSize
            height: example.selectedSize
            visible: example.showIndicator
            sourceComponent: example.settings.contained ? contained : plain
            Component {
                id: contained
                M.ContainedLoadingIndicator {
                    objectName: "currentLoadingIndicator"
                    progress: example.progress
                    Accessible.name: "正在刷新内容"
                }
            }
            Component {
                id: plain
                M.LoadingIndicator {
                    objectName: "currentLoadingIndicator"
                    progress: example.progress
                    Accessible.name: "正在加载内容"
                }
            }
        }
    }

    ColumnLayout {
        visible: example.settings.determinate
        Layout.fillWidth: true
        spacing: 8

        Text {
            text: "选择进度（模拟下拉刷新 0%–100%）"
            color: Theme.colors.onSurfaceVariant
            font.family: Typography.bodyMedium.family
            font.pixelSize: Typography.bodyMedium.pixelSize
        }

        Flow {
            Layout.fillWidth: true
            spacing: 8
            Repeater {
                model: [0, 0.25, 0.5, 0.75, 1]
                delegate: M.OutlinedToggleButton {
                    id: step
                    required property real modelData
                    required property int index
                    objectName: "loading-progress-" + index
                    buttonSize: M.ToggleButtonSize.extraSmall
                    checked: Math.abs(example.settings.progress - step.modelData) < 0.001
                    onCheckedChange: () => example.settings.progress = modelData
                    Text { text: Math.round(step.modelData * 100) + "%" }
                }
            }
        }
    }

    Text {
        text: "常见场景"
        color: Theme.colors.onSurface
        font.family: Typography.titleMedium.family
        font.pixelSize: Typography.titleMedium.pixelSize
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: sceneLayout.implicitHeight + 32
        radius: 24
        color: example.backdrop
        LayoutMirroring.enabled: example.settings.rtl
        LayoutMirroring.childrenInherit: true

        GridLayout {
            id: sceneLayout
            columns: parent.width >= 400 ? 2 : 1
            anchors.fill: parent
            anchors.margins: 16
            columnSpacing: 24
            rowSpacing: 16

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "默认与带容器对比"
                    color: Theme.colors.onSurface
                    font.family: Typography.bodyMedium.family
                    font.pixelSize: Typography.bodyMedium.pixelSize
                }
                Row {
                    spacing: 20
                    M.LoadingIndicator {
                        objectName: "uncontainedSample"
                        visible: example.settings.determinate || example.settings.running
                        progress: example.progress
                        Accessible.name: "页面加载中"
                    }
                    M.ContainedLoadingIndicator {
                        objectName: "containedSample"
                        visible: example.settings.determinate || example.settings.running
                        progress: example.progress
                        Accessible.name: "正在刷新列表"
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    text: "按钮内短时操作"
                    color: Theme.colors.onSurface
                    font.family: Typography.bodyMedium.family
                    font.pixelSize: Typography.bodyMedium.pixelSize
                }
                RowLayout {
                    spacing: 12
                    M.Button {
                        objectName: "loadingActionButton"
                        Text { text: example.actionBusy ? "正在检查…" : "检查更新" }
                        enabled: !example.actionBusy
                        onClick: () => {
                            example.actionBusy = true;
                            actionTimer.restart();
                        }
                    }
                    M.LoadingIndicator {
                        objectName: "buttonLoadingIndicator"
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        visible: example.actionBusy && !actionDelay.running
                        Accessible.name: "正在检查更新"
                    }
                }
            }
        }
    }
}
