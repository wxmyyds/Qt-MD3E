import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    readonly property QtObject spec: Appearance.progressIndicator
    readonly property real selectedThickness: settings.thick ? 8 : spec.activeThickness
    readonly property var circularScales: [0.6, 1, 1.8]
    readonly property real selectedScale: circularScales[settings.sizeIndex] ?? 1
    property real animatedProgress: settings.progress
    property bool uploadBusy: false
    property real uploadProgress: NaN
    spacing: 16

    Behavior on animatedProgress {
        NumberAnimation {
            duration: example.spec.progressDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Appearance.curves.standard
        }
    }

    FrameAnimation {
        id: uploadAnim
        running: example.uploadBusy
        property real elapsed: 0
        onTriggered: {
            elapsed += frameTime;
            if (elapsed < 1.0) {
                example.uploadProgress = NaN;
            } else if (elapsed < 3.2) {
                example.uploadProgress = Math.min(1, (elapsed - 1.0) / 2.0);
            } else {
                example.uploadProgress = 1;
                example.uploadBusy = false;
                elapsed = 0;
            }
        }
    }

    Text {
        objectName: "progressSummary"
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: (example.settings.variant === "circular" ? "圆形进度指示器" : "线性进度指示器")
            + " · " + (example.settings.wavy ? "波浪（Wavy）" : "平直（Flat）")
            + " · " + (example.settings.indeterminate
                ? (!example.settings.running ? "已停止"
                    : !currentIndicator.active ? "等待延迟显示（200 ms）" : "不确定加载中")
                : "确定进度 " + Math.round(currentIndicator.clampedProgress * 100) + "%")
            + " · 线宽 " + example.selectedThickness + " dp"
        color: Theme.colors.onSurface
        font.family: Typography.bodyLarge.family
        font.pixelSize: Typography.bodyLarge.pixelSize
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: example.settings.variant === "circular"
            ? Math.max(168, currentIndicator.height + 64)
            : 136
        radius: 24
        color: example.backdrop
        LayoutMirroring.enabled: example.settings.rtl
        LayoutMirroring.childrenInherit: true

        M.ProgressIndicator {
            id: currentIndicator
            objectName: "currentProgressIndicator"
            anchors.centerIn: parent
            variant: example.settings.variant
            wavy: example.settings.wavy
            activeThickness: example.selectedThickness
            trackThickness: example.selectedThickness
            trackVisible: example.settings.trackVisible
            stopIndicatorVisible: example.settings.stopIndicatorVisible
            running: example.settings.running
            showDelay: example.settings.delayed ? 200 : 0
            progress: example.settings.indeterminate ? NaN : example.animatedProgress
            width: isCircular
                ? Math.round(implicitWidth * example.selectedScale)
                : Math.max(spec.minimumLinearWidth, parent.width - 64)
            height: isCircular
                ? Math.round(implicitHeight * example.selectedScale)
                : implicitHeight
            Accessible.name: example.settings.indeterminate ? "正在加载页面" : "文件传输进度"
        }
    }

    ColumnLayout {
        visible: !example.settings.indeterminate
        Layout.fillWidth: true
        spacing: 8

        Text {
            text: "切换确定进度（0% 仅显示轨道，开始后先显示起点圆点；波浪形状在 ≤10% 与 ≥95% 时自动收平）"
            color: Theme.colors.onSurfaceVariant
            font.family: Typography.bodyMedium.family
            font.pixelSize: Typography.bodyMedium.pixelSize
        }

        Flow {
            Layout.fillWidth: true
            spacing: 8
            Repeater {
                model: [0, 0.02, 0.08, 0.35, 0.65, 0.96, 1]
                delegate: M.Button {
                    required property real modelData
                    required property int index
                    objectName: "progress-step-" + index
                    size: "extraSmall"
                    text: Math.round(modelData * 100) + "%"
                    variant: Math.abs(example.settings.progress - modelData) < 0.005 ? "tonal" : "outlined"
                    onClicked: example.settings.progress = modelData
                }
            }
        }
    }

    Text {
        text: "典型场景"
        color: Theme.colors.onSurface
        font.family: Typography.titleMedium.family
        font.pixelSize: Typography.titleMedium.pixelSize
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: sceneColumn.implicitHeight + 32
        radius: 24
        color: example.backdrop
        LayoutMirroring.enabled: example.settings.rtl
        LayoutMirroring.childrenInherit: true

        ColumnLayout {
            id: sceneColumn
            anchors.fill: parent
            anchors.margins: 16
            spacing: 20

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 10
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12
                    Text {
                        Layout.fillWidth: true
                        text: "从不确定平滑过渡到确定进度（卡片边缘）"
                        color: Theme.colors.onSurface
                        font.family: Typography.bodyMedium.family
                        font.pixelSize: Typography.bodyMedium.pixelSize
                    }
                    M.Button {
                        objectName: "handoffDemoButton"
                        size: "extraSmall"
                        variant: "tonal"
                        text: example.uploadBusy ? "同步中…" : "模拟同步"
                        enabled: !example.uploadBusy
                        onClicked: {
                            uploadAnim.elapsed = 0;
                            example.uploadProgress = NaN;
                            example.uploadBusy = true;
                        }
                    }
                }
                M.ProgressIndicator {
                    objectName: "handoffProgressIndicator"
                    Layout.fillWidth: true
                    Layout.leftMargin: spec.linearEdgeInset
                    Layout.rightMargin: spec.linearEdgeInset
                    wavy: example.settings.wavy
                    running: example.uploadBusy
                    progress: example.uploadBusy ? example.uploadProgress : 1
                    Accessible.name: "正在同步数据"
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 24

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: "线性与圆形对比"
                        color: Theme.colors.onSurface
                        font.family: Typography.bodyMedium.family
                        font.pixelSize: Typography.bodyMedium.pixelSize
                    }
                    RowLayout {
                        spacing: 16
                        M.ProgressIndicator {
                            objectName: "linearSample"
                            width: 140
                            wavy: true
                            progress: 0.6
                            Accessible.name: "下载文章进度"
                        }
                        M.ProgressIndicator {
                            objectName: "circularSample"
                            variant: "circular"
                            wavy: true
                            progress: 0.6
                            Accessible.name: "缓冲音频进度"
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: "按钮内加载（平直无轨道，同文字色）"
                        color: Theme.colors.onSurface
                        font.family: Typography.bodyMedium.family
                        font.pixelSize: Typography.bodyMedium.pixelSize
                    }
                    M.Button {
                        id: submitBtn
                        objectName: "inButtonSample"
                        text: "正在提交表单"
                        contentItem: Row {
                            spacing: 8
                            M.ProgressIndicator {
                                objectName: "inButtonProgress"
                                anchors.verticalCenter: parent.verticalCenter
                                variant: "circular"
                                width: 20
                                height: 20
                                wavy: false
                                trackVisible: false
                                indicatorColor: Theme.colors.onPrimary
                                progress: NaN
                                Accessible.name: "正在提交表单"
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: submitBtn.text
                                color: Theme.colors.onPrimary
                                font.family: Typography.labelLarge.family
                                font.pixelSize: Typography.labelLarge.pixelSize
                                font.weight: Typography.labelLarge.weight
                            }
                        }
                    }
                }
            }
        }
    }
}
