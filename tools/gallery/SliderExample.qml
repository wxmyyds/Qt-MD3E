import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example

    required property QtObject settings
    spacing: 20
    LayoutMirroring.enabled: settings.rtl
    LayoutMirroring.childrenInherit: true

    function canRelease() {
        return !settings.discrete && !volumeState.isDragging && !balanceState.isDragging
            && !rangeState.isDragging && !lampState.isDragging && !warmState.isDragging
            && volumeState.value === 60 && balanceState.value === 0
            && rangeState.activeRangeStart === 20 && rangeState.activeRangeEnd === 80
            && lampState.value === 70 && warmState.value === 0;
    }

    readonly property int resolvedSize: ({
        extraSmall: M.SliderDefaults.XSmall, small: M.SliderDefaults.Small,
        medium: M.SliderDefaults.Medium, large: M.SliderDefaults.Large,
        extraLarge: M.SliderDefaults.XLarge
    })[settings.size]

    // 实时音视频控制预览卡片：演示标准、居中、区间和垂直滑块的真实联动。
    Rectangle {
        objectName: "sliderPreviewCard"
        Layout.fillWidth: true
        implicitHeight: previewColumn.implicitHeight + 40
        radius: 16
        color: Theme.colors.surfaceContainerLowest
        border.width: 1
        border.color: Theme.colors.outlineVariant

        ColumnLayout {
            id: previewColumn
            anchors.fill: parent
            anchors.margins: 20
            spacing: 24

            // 1. 标准滑块（支持尺寸预设、步进刻度、内嵌图标与数值提示气泡）
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "媒体音量（标准滑块）"
                        color: Theme.colors.onSurface
                        font.family: Typography.titleMedium.family
                        font.pixelSize: Typography.titleMedium.pixelSize
                        Layout.fillWidth: true
                    }
                    Text {
                        objectName: "sliderVolumeLabel"
                        text: Math.round(volumeState.value) + "%"
                        color: Theme.colors.primary
                        font.family: Typography.labelLarge.family
                        font.pixelSize: Typography.labelLarge.pixelSize
                    }
                }

                M.SliderState {
                    id: volumeState
                    value: 60
                    steps: example.settings.discrete ? 9 : 0
                    trackRange: Qt.point(0, 100)
                }

                M.Slider {
                    id: volumeSlider
                    objectName: "galleryStandardSlider"
                    Layout.fillWidth: true
                    state: volumeState
                    enabled: example.settings.enabled
                    sliderSize: example.resolvedSize
                    showValueIndicator: example.settings.showValueIndicator
                    valueFormatter: v => Math.round(v) + "%"
                    Accessible.name: "媒体音量"
                    track: M.SliderDefaults.Track {
                        sliderState: volumeState
                        enabled: volumeSlider.enabled
                        sliderSize: volumeSlider.sliderSize
                        colors: volumeSlider.colors
                        drawStopIndicator: example.settings.showStopIndicator
                        insetIcon: example.settings.insetIcon
                            ? (volumeState.value <= 0 ? "volume_off" : "volume_up")
                            : ""
                    }
                }
            }

            // 2. 居中滑块（从中心 0 点向正负双向展开，适用于均衡器/声道平衡）
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "声道平衡（居中滑块）"
                        color: Theme.colors.onSurface
                        font.family: Typography.titleMedium.family
                        font.pixelSize: Typography.titleMedium.pixelSize
                        Layout.fillWidth: true
                    }
                    Text {
                        objectName: "sliderBalanceLabel"
                        text: {
                            const v = Math.round(example.settings.rtl ? -balanceState.value : balanceState.value);
                            return v === 0 ? "居中 (0)" : (v > 0 ? "右 +" + v : "左 " + v);
                        }
                        color: Theme.colors.primary
                        font.family: Typography.labelLarge.family
                        font.pixelSize: Typography.labelLarge.pixelSize
                    }
                }

                M.SliderState {
                    id: balanceState
                    value: 0
                    steps: example.settings.discrete ? 9 : 0
                    trackRange: Qt.point(-50, 50)
                }

                M.Slider {
                    id: balanceSlider
                    objectName: "galleryCenteredSlider"
                    Layout.fillWidth: true
                    state: balanceState
                    enabled: example.settings.enabled
                    sliderSize: example.resolvedSize
                    showValueIndicator: example.settings.showValueIndicator
                    Accessible.name: "声道平衡"
                    track: M.SliderDefaults.CenteredTrack {
                        sliderState: balanceState
                        enabled: balanceSlider.enabled
                        sliderSize: balanceSlider.sliderSize
                        colors: balanceSlider.colors
                        drawStopIndicator: example.settings.showStopIndicator
                    }
                }
            }

            // 3. 区间滑块（双滑块选择最小与最大阈值）
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "频率滤波范围（区间滑块）"
                        color: Theme.colors.onSurface
                        font.family: Typography.titleMedium.family
                        font.pixelSize: Typography.titleMedium.pixelSize
                        Layout.fillWidth: true
                    }
                    Text {
                        objectName: "sliderRangeLabel"
                        text: Math.round(rangeState.activeRangeStart) + " – " + Math.round(rangeState.activeRangeEnd) + " Hz"
                        color: Theme.colors.primary
                        font.family: Typography.labelLarge.family
                        font.pixelSize: Typography.labelLarge.pixelSize
                    }
                }

                M.RangeSliderState {
                    id: rangeState
                    activeRangeStart: 20
                    activeRangeEnd: 80
                    steps: example.settings.discrete ? 9 : 0
                    trackRange: Qt.point(0, 100)
                }

                M.RangeSlider {
                    id: freqRangeSlider
                    objectName: "galleryRangeSlider"
                    Layout.fillWidth: true
                    state: rangeState
                    enabled: example.settings.enabled
                    sliderSize: example.resolvedSize
                    showValueIndicator: example.settings.showValueIndicator
                    Accessible.name: "频率滤波范围"
                    track: M.SliderDefaults.Track {
                        rangeSliderState: rangeState
                        enabled: freqRangeSlider.enabled
                        sliderSize: freqRangeSlider.sliderSize
                        colors: freqRangeSlider.colors
                        drawStopIndicator: example.settings.showStopIndicator
                    }
                }
            }

            // 4. 垂直滑块（底部为 0、顶部为 100，演示亮度与色温）
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "室内灯光亮度（垂直滑块）"
                    color: Theme.colors.onSurface
                    font.family: Typography.titleMedium.family
                    font.pixelSize: Typography.titleMedium.pixelSize
                }

                RowLayout {
                    spacing: 32

                    ColumnLayout {
                        spacing: 6
                        M.SliderState {
                            id: lampState
                            value: 70
                            steps: example.settings.discrete ? 4 : 0
                            trackRange: Qt.point(0, 100)
                        }
                        M.VerticalSlider {
                            topToBottom: false
                            id: lampSlider
                            objectName: "galleryVerticalSlider"
                            Layout.alignment: Qt.AlignHCenter
                            implicitHeight: 180
                            state: lampState
                            enabled: example.settings.enabled
                            sliderSize: example.resolvedSize
                            showValueIndicator: example.settings.showValueIndicator
                            Accessible.name: "主灯亮度"
                            track: M.SliderDefaults.Track {
                                sliderState: lampState
                                enabled: lampSlider.enabled
                                sliderSize: lampSlider.sliderSize
                                colors: lampSlider.colors
                                drawStopIndicator: example.settings.showStopIndicator
                                insetIcon: example.settings.insetIcon ? "light_mode" : ""
                            }
                        }
                        Text {
                            objectName: "sliderVerticalLabel"
                            Layout.alignment: Qt.AlignHCenter
                            text: "主灯 " + Math.round(lampState.value) + "%"
                            color: Theme.colors.onSurfaceVariant
                            font.family: Typography.labelMedium.family
                            font.pixelSize: Typography.labelMedium.pixelSize
                        }
                    }

                    ColumnLayout {
                        spacing: 6
                        M.SliderState {
                            id: warmState
                            value: 0
                            steps: example.settings.discrete ? 4 : 0
                            trackRange: Qt.point(-50, 50)
                        }
                        M.VerticalSlider {
                            topToBottom: false
                            id: warmSlider
                            objectName: "galleryVerticalCenteredSlider"
                            Layout.alignment: Qt.AlignHCenter
                            implicitHeight: 180
                            state: warmState
                            enabled: example.settings.enabled
                            sliderSize: example.resolvedSize
                            showValueIndicator: example.settings.showValueIndicator
                            Accessible.name: "色温偏移"
                            track: M.SliderDefaults.CenteredTrack {
                                sliderState: warmState
                                enabled: warmSlider.enabled
                                sliderSize: warmSlider.sliderSize
                                colors: warmSlider.colors
                                drawStopIndicator: example.settings.showStopIndicator
                            }
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "色温 " + Math.round(warmState.value)
                            color: Theme.colors.onSurfaceVariant
                            font.family: Typography.labelMedium.family
                            font.pixelSize: Typography.labelMedium.pixelSize
                        }
                    }
                }
            }
        }
    }
}
