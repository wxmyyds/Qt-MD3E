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
    property bool actionBusy: false
    spacing: 16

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
                ? "进度驱动 " + Math.round(currentIndicator.clampedProgress * 100) + "%"
                : (!example.settings.running ? "已停止"
                    : !currentIndicator.active ? "等待延迟显示（" + example.settings.delayMs + " ms）" : "循环形变中"))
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

        M.LoadingIndicator {
            id: currentIndicator
            objectName: "currentLoadingIndicator"
            anchors.centerIn: parent
            width: example.selectedSize
            height: example.selectedSize
            contained: example.settings.contained
            running: example.settings.running
            showDelay: example.settings.delayed ? example.settings.delayMs : 0
            progress: example.settings.determinate ? example.settings.progress : NaN
            Accessible.name: example.settings.determinate ? "正在刷新内容" : "正在加载内容"
        }
    }

    ColumnLayout {
        visible: example.settings.determinate
        Layout.fillWidth: true
        spacing: 8

        Text {
            text: "拖动进度（模拟下拉刷新阈值拉拽 0%–100%）"
            color: Theme.colors.onSurfaceVariant
            font.family: Typography.bodyMedium.family
            font.pixelSize: Typography.bodyMedium.pixelSize
        }

        Flow {
            Layout.fillWidth: true
            spacing: 8
            Repeater {
                model: [0, 0.25, 0.5, 0.75, 1]
                delegate: M.Button {
                    required property real modelData
                    required property int index
                    objectName: "loading-progress-" + index
                    size: "extraSmall"
                    text: Math.round(modelData * 100) + "%"
                    variant: Math.abs(example.settings.progress - modelData) < 0.01 ? "tonal" : "outlined"
                    onClicked: example.settings.progress = modelData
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

        RowLayout {
            id: sceneLayout
            anchors.fill: parent
            anchors.margins: 16
            spacing: 24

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
                        running: example.settings.running
                        progress: example.settings.determinate ? example.settings.progress : NaN
                        Accessible.name: "页面加载中"
                    }
                    M.LoadingIndicator {
                        objectName: "containedSample"
                        contained: true
                        running: example.settings.running
                        progress: example.settings.determinate ? example.settings.progress : NaN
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
                        id: checkBtn
                        objectName: "loadingActionButton"
                        text: example.actionBusy ? "正在检查…" : "检查更新"
                        enabled: !example.actionBusy
                        onClicked: {
                            example.actionBusy = true;
                            actionTimer.restart();
                        }
                    }
                    M.LoadingIndicator {
                        objectName: "buttonLoadingIndicator"
                        width: 28
                        height: 28
                        running: example.actionBusy
                        showDelay: 200
                        Accessible.name: "正在检查更新"
                    }
                }
            }
        }
    }
}
