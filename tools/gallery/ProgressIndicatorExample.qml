pragma ComponentBehavior: Bound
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
    readonly property bool circular: settings.variant === "circular"
    readonly property real progress: settings.indeterminate ? NaN : animatedProgress
    readonly property string progressLabel: settings.indeterminate ? "正在加载页面" : "文件传输进度"
    readonly property real syncProgress: uploadBusy ? uploadProgress : 1
    property real animatedProgress: settings.progress
    property bool uploadBusy: false
    property real uploadProgress: NaN
    function canRelease() {
        return !uploadBusy && !submitTimer.running && animatedProgress === settings.progress;
    }
    spacing: 16

    Behavior on animatedProgress {
        NumberAnimation {
            duration: example.spec.progressDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Appearance.curves.standard
        }
    }

    Timer {
        id: delay
        interval: 200
        running: example.visible && example.settings.indeterminate && example.settings.running && example.settings.delayed
    }

    Timer { id: submitTimer; interval: 1500 }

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
                    : delay.running ? "等待延迟显示（200 ms）" : "不确定加载中")
                : "确定进度 " + Math.round(example.animatedProgress * 100) + "%")
            + " · 线宽 " + example.selectedThickness + " dp"
        color: Theme.colors.onSurface
        font.family: Typography.bodyLarge.family
        font.pixelSize: Typography.bodyLarge.pixelSize
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: example.circular
            ? Math.max(168, indicator.height + 64)
            : 136
        radius: 24
        color: example.backdrop
        LayoutMirroring.enabled: example.settings.rtl
        LayoutMirroring.childrenInherit: true

        Loader {
            id: indicator
            anchors.centerIn: parent
            visible: !example.settings.indeterminate || (example.settings.running && !delay.running)
            width: example.circular ? Math.round(implicitWidth * example.selectedScale)
                : Math.max(example.spec.minimumLinearWidth, parent.width - 64)
            height: example.circular ? width : implicitHeight
            sourceComponent: example.circular ? (example.settings.wavy ? circularWavy : circularFlat)
                : (example.settings.wavy ? linearWavy : linear)
            Component {
                id: linear
                M.LinearProgressIndicator {
                    objectName: "currentProgressIndicator"
                    progress: example.progress
                    strokeWidth: example.selectedThickness
                    trackStrokeWidth: example.selectedThickness
                    trackColor: example.settings.trackVisible ? M.ProgressIndicatorDefaults.linearTrackColor : "transparent"
                    drawStopIndicator: example.settings.stopIndicatorVisible
                    Accessible.name: example.progressLabel
                }
            }
            Component {
                id: linearWavy
                M.LinearWavyProgressIndicator {
                    objectName: "currentProgressIndicator"
                    progress: example.progress
                    strokeWidth: example.selectedThickness
                    trackStrokeWidth: example.selectedThickness
                    trackColor: example.settings.trackVisible ? M.WavyProgressIndicatorDefaults.trackColor : "transparent"
                    drawStopIndicator: example.settings.stopIndicatorVisible
                    Accessible.name: example.progressLabel
                }
            }
            Component {
                id: circularFlat
                M.CircularProgressIndicator {
                    objectName: "currentProgressIndicator"
                    progress: example.progress
                    strokeWidth: example.selectedThickness
                    trackStrokeWidth: example.selectedThickness
                    trackColor: example.settings.trackVisible ? M.ProgressIndicatorDefaults.circularDeterminateTrackColor : "transparent"
                    Accessible.name: example.progressLabel
                }
            }
            Component {
                id: circularWavy
                M.CircularWavyProgressIndicator {
                    objectName: "currentProgressIndicator"
                    progress: example.progress
                    strokeWidth: example.selectedThickness
                    trackStrokeWidth: example.selectedThickness
                    trackColor: example.settings.trackVisible ? M.WavyProgressIndicatorDefaults.trackColor : "transparent"
                    Accessible.name: example.progressLabel
                }
            }
        }
    }

    ColumnLayout {
        visible: !example.settings.indeterminate
        Layout.fillWidth: true
        spacing: 8

        Text {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            text: "切换确定进度（波浪形状在 ≤10% 与 ≥95% 时自动收平）"
            color: Theme.colors.onSurfaceVariant
            font.family: Typography.bodyMedium.family
            font.pixelSize: Typography.bodyMedium.pixelSize
        }

        Flow {
            Layout.fillWidth: true
            spacing: 8
            Repeater {
                model: [0, 0.02, 0.08, 0.35, 0.65, 0.96, 1]
                delegate: M.OutlinedToggleButton {
                    id: step
                    required property real modelData
                    required property int index
                    objectName: "progress-step-" + index
                    buttonSize: M.ToggleButtonSize.extraSmall
                    checked: Math.abs(example.settings.progress - step.modelData) < 0.001
                    onCheckedChange: () => example.settings.progress = modelData
                    Text { text: Math.round(step.modelData * 100) + "%" }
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
                        wrapMode: Text.Wrap
                        color: Theme.colors.onSurface
                        font.family: Typography.bodyMedium.family
                        font.pixelSize: Typography.bodyMedium.pixelSize
                    }
                    M.FilledTonalButton {
                        objectName: "handoffDemoButton"
                        minContainerHeight: M.ButtonDefaults.extraSmallContainerHeight
                        shapes: M.ButtonDefaults.shapesFor(minContainerHeight)
                        Text { text: example.uploadBusy ? "同步中…" : "模拟同步" }
                        enabled: !example.uploadBusy
                        onClick: () => {
                            uploadAnim.elapsed = 0;
                            example.uploadProgress = NaN;
                            example.uploadBusy = true;
                        }
                    }
                }
                Loader {
                    Layout.fillWidth: true
                    Layout.leftMargin: example.spec.linearEdgeInset
                    Layout.rightMargin: example.spec.linearEdgeInset
                    sourceComponent: example.settings.wavy ? syncWave : syncFlat
                    Component {
                        id: syncWave
                        M.LinearWavyProgressIndicator {
                            objectName: "handoffProgressIndicator"
                            progress: example.syncProgress
                            Accessible.name: "正在同步数据"
                        }
                    }
                    Component {
                        id: syncFlat
                        M.LinearProgressIndicator {
                            objectName: "handoffProgressIndicator"
                            progress: example.syncProgress
                            Accessible.name: "正在同步数据"
                        }
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: width >= 440 ? 2 : 1
                columnSpacing: 24
                rowSpacing: 16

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
                        M.LinearWavyProgressIndicator {
                            objectName: "linearSample"
                            Layout.preferredWidth: 140
                            progress: 0.6
                            Accessible.name: "下载文章进度"
                        }
                        M.CircularWavyProgressIndicator {
                            objectName: "circularSample"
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
                        objectName: "inButtonSample"
                        onClick: () => submitTimer.start()
                        enabled: !submitTimer.running
                        M.CircularProgressIndicator {
                            objectName: "inButtonProgress"
                            visible: submitTimer.running
                            Layout.preferredWidth: 20
                            Layout.preferredHeight: 20
                            trackColor: "transparent"
                            color: parent.contentColor
                            Accessible.name: "正在提交表单"
                        }
                        Text { text: submitTimer.running ? "正在提交表单" : "提交表单" }
                    }
                }
            }
        }
    }
}
