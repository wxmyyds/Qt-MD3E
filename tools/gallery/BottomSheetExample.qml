pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    readonly property bool modal: settings.variant === "modal"
    readonly property var cities: ["杭州", "苏州", "南京", "上海", "成都", "重庆", "西安", "昆明",
                                   "厦门", "青岛", "大连", "北京", "天津", "长沙", "广州", "深圳",
                                   "武汉", "宁波", "福州", "南昌", "贵阳", "桂林", "大理", "丽江"]
    readonly property var destinations: settings.longContent ? cities : cities.slice(0, 2)
    property string destination: cities[0]
    spacing: 16

    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: example.modal ? "模态面板打开后，点击遮罩可关闭面板。"
                            : "标准面板打开后，仍可点击背景中的“下一站”切换目的地。"
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodyMedium.family
        font.pixelSize: Typography.bodyMedium.pixelSize
    }

    Rectangle {
        objectName: "bottomSheetPreview"
        Layout.fillWidth: true
        implicitHeight: 420
        color: Theme.colors.surface
        clip: true
        LayoutMirroring.enabled: example.settings.rtl
        LayoutMirroring.childrenInherit: true

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 32
            spacing: 12
            Text {
                objectName: "bottomSheetDestination"
                anchors.horizontalCenter: parent.horizontalCenter
                text: "目的地：" + example.destination
                color: Theme.colors.onSurface
                font.family: Typography.titleLarge.family
                font.pixelSize: Typography.titleLarge.pixelSize
            }
            Row {
                spacing: 8
                M.Button {
                    objectName: "openBottomSheet"
                    Text { text: "选择目的地" }
                    enabled: example.modal || standard.sheetState.targetValue === M.SheetValue.Hidden
                    onClick: () => {
                        if (example.modal)
                            modalLoader.active = true;
                        else
                            standard.sheetState.show();
                    }
                }
                M.FilledTonalButton {
                    objectName: "bottomSheetNext"
                    Text { text: "下一站" }
                    onClick: () => {
                        const stops = example.destinations;
                        example.destination = stops[(stops.indexOf(example.destination) + 1) % stops.length];
                    }
                }
            }
        }

        M.BottomSheet {
            id: standard
            objectName: "standardBottomSheet"
            anchors.fill: parent
            visible: !example.modal
            gesturesEnabled: example.settings.gesturesEnabled
            dragHandle: example.settings.withHandle ? handle : null
            content: Destinations { controller: standard.sheetState }
            onVisibleChanged: if (!visible) sheetState.hide()
        }

        Loader {
            id: modalLoader
            objectName: "modalBottomSheetLoader"
            active: false
            visible: example.modal
            onVisibleChanged: if (!visible) active = false
            function unloadHidden() {
                if (item?.sheetState.targetValue === M.SheetValue.Hidden) active = false;
            }
            sourceComponent: M.ModalBottomSheet {
                id: modalSheet
                sheetState: M.SheetState {
                    onCurrentValueChanged: if (currentValue === M.SheetValue.Hidden) Qt.callLater(modalLoader.unloadHidden)
                }
                sheetGesturesEnabled: example.settings.gesturesEnabled
                dragHandle: example.settings.withHandle ? handle : null
                content: Destinations { controller: modalSheet.sheetState }
                onDismissRequest: modalLoader.active = false
            }
        }
    }

    Component {
        id: handle
        M.BottomSheetDragHandle {}
    }

    component Destinations: Column {
        id: options
        required property M.SheetState controller
        LayoutMirroring.enabled: example.settings.rtl
        LayoutMirroring.childrenInherit: true
        padding: 16
        topPadding: example.settings.withHandle ? 0 : 16

        RowLayout {
            width: options.width - options.leftPadding - options.rightPadding
            Text {
                objectName: "bottomSheetTitle"
                Layout.fillWidth: true
                text: "选择目的地"
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                color: Theme.colors.onSurface
                font.family: Typography.titleMedium.family
                font.pixelSize: Typography.titleMedium.pixelSize
            }
            M.TextButton {
                id: expandButton
                objectName: "bottomSheetExpand"
                readonly property bool expanded: options.controller.targetValue === M.SheetValue.Expanded
                visible: example.settings.longContent
                Text { text: expandButton.expanded ? "收起" : "展开" }
                onClick: () => expanded ? options.controller.partialExpand() : options.controller.expand()
            }
            M.TextButton {
                objectName: "bottomSheetClose"
                Text { text: "关闭" }
                enabled: options.controller.currentValue !== M.SheetValue.Hidden
                onClick: () => options.controller.hide()
            }
        }
        Repeater {
            model: example.destinations
            delegate: M.TextButton {
                id: city
                required property string modelData
                required property int index
                objectName: "bottomSheetCity-" + index
                width: options.width - options.leftPadding - options.rightPadding
                colors: example.destination === modelData ? M.ButtonDefaults.filledTonalButtonColors() : M.ButtonDefaults.textButtonColors()
                Accessible.selected: example.destination === modelData
                onClick: () => example.destination = modelData
                Text { text: city.modelData }
            }
        }
    }
}
