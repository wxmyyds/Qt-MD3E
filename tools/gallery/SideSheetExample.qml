pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    readonly property bool modal: settings.variant === "modal"
        || (settings.variant === "auto" && preview.width < settings.sheetWidth + 220)
    readonly property var trips: [
        ["杭州", "西湖", "灵隐寺"], ["苏州", "拙政园", "虎丘"], ["南京", "玄武湖", "明孝陵"],
        ["上海", "外滩", "豫园"], ["成都", "杜甫草堂", "武侯祠"], ["重庆", "洪崖洞", "磁器口"],
        ["西安", "大雁塔", "古城墙"], ["昆明", "翠湖", "滇池"], ["厦门", "鼓浪屿", "白城沙滩"],
        ["青岛", "栈桥", "八大关"], ["大连", "星海广场", "老虎滩"], ["北京", "故宫", "颐和园"],
        ["天津", "五大道", "古文化街"], ["长沙", "橘子洲", "岳麓山"], ["广州", "白云山", "沙面"],
        ["武汉", "黄鹤楼", "东湖"], ["宁波", "天一阁", "月湖"], ["福州", "三坊七巷", "西湖公园"]
    ]
    property int city: -1
    property int draft: -1
    property int stop: 0
    property bool editing: false
    readonly property bool subpage: settings.withBack && editing
    readonly property var trip: trips[city < 0 ? stop % trips.length : city]
    readonly property int placeIndex: city < 0 ? Math.floor(stop / trips.length) % 2 : stop % 2
    readonly property string title: settings.withBack && !editing ? "筛选" : "城市"
    spacing: 16

    property bool keyboardEntry: false
    function focusStandard() {
        if (!modal && standard.visible && standard.sheetState.targetValue === M.SheetValue.Expanded)
            standard.nextItemInFocusChain(true).forceActiveFocus(keyboardEntry ? Qt.TabFocusReason : Qt.OtherFocusReason);
    }
    function showStandard() {
        standard.sheetState.show();
        Qt.callLater(focusStandard);
    }

    function open() {
        draft = city;
        editing = false;
        keyboardEntry = openButton.visualFocus;
        if (modal) modalLoader.active = true;
        else showStandard();
    }

    function apply() {
        city = draft;
        stop = 0;
        if (modal) modalLoader.item.sheetState.hide();
        else standard.sheetState.hide();
    }

    // Transfer an open filter, including its draft, when the host changes mode.
    onModalChanged: {
        if (!visible || !standard || !modalLoader) return;
        if (modal) {
            const opened = standard.sheetState.targetValue === M.SheetValue.Expanded;
            standard.sheetState.hide();
            modalLoader.active = opened;
        } else if (modalLoader.active) {
            const opened = modalLoader.item.sheetState.targetValue === M.SheetValue.Expanded;
            keyboardEntry = keyboardEntry || !!Window.window.activeFocusItem?.visualFocus;
            modalLoader.active = false;
            if (opened) {
                openButton.forceActiveFocus(keyboardEntry ? Qt.TabFocusReason : Qt.OtherFocusReason);
                showStandard();
            }
        }
    }

    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: example.modal ? "模态面板覆盖窗口，点击遮罩可取消筛选。"
                            : "标准面板为正文留出空间，筛选时仍可切换景点。"
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodyMedium.family
        font.pixelSize: Typography.bodyMedium.pixelSize
    }

    Rectangle {
        id: preview
        objectName: "sideSheetPreview"
        Layout.fillWidth: true
        implicitHeight: 440
        color: Theme.colors.surface
        clip: true
        LayoutMirroring.enabled: example.settings.rtl
        LayoutMirroring.childrenInherit: true

        Item {
            id: body
            objectName: "sideSheetBody"
            width: Math.max(0, preview.width - (example.modal ? 0 : standard.width))
            height: preview.height
            x: example.settings.rtl ? preview.width - width : 0
            clip: true

            Column {
                anchors.centerIn: parent
                spacing: 16
                Text {
                    objectName: "sideSheetFilter"
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: example.city < 0 ? "全部城市" : example.trip[0]
                    color: Theme.colors.onSurfaceVariant
                    font.family: Typography.bodyMedium.family
                    font.pixelSize: Typography.bodyMedium.pixelSize
                }
                Text {
                    objectName: "sideSheetPlace"
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: example.trip[1 + example.placeIndex]
                    color: Theme.colors.onSurface
                    font.family: Typography.titleLarge.family
                    font.pixelSize: Typography.titleLarge.pixelSize
                }
                M.Button {
                    id: openButton
                    objectName: "openSideSheet"
                    anchors.horizontalCenter: parent.horizontalCenter
                    Text { text: "筛选城市" }
                    enabled: example.modal || !standard.sheetState.isVisible || standard.sheetState.targetValue === M.SheetValue.Hidden
                    onClick: () => example.open()
                }
                M.FilledTonalButton {
                    objectName: "sideSheetNext"
                    anchors.horizontalCenter: parent.horizontalCenter
                    Text { text: "下一景点" }
                    onClick: () => example.stop++
                }
            }
        }

        M.SideSheet {
            id: standard
            objectName: "standardSideSheet"
            visible: !example.modal
            onVisibleChanged: if (!example.visible) sheetState.hide()
            x: example.settings.rtl ? 0 : preview.width - width
            width: implicitWidth
            height: preview.height
            sheetWidth: example.settings.sheetWidth
            detached: example.settings.detached
            showDivider: example.settings.showDivider
            headline: Text { text: example.title }
            navigationIcon: example.subpage ? back : null
            content: filters
            actions: buttons
        }

        Loader {
            id: modalLoader
            objectName: "modalSideSheetLoader"
            active: false
            onVisibleChanged: if (!visible) active = false
            function unloadHidden() {
                if (item?.sheetState.targetValue === M.SheetValue.Hidden && !item.sheetState.isAnimationRunning)
                    active = false;
            }
            sourceComponent: M.ModalSideSheet {
                sheetState: M.SheetState {
                    enabledValues: [M.SheetValue.Hidden, M.SheetValue.Expanded]
                    onIsAnimationRunningChanged: if (!isAnimationRunning) Qt.callLater(modalLoader.unloadHidden)
                    onCurrentValueChanged: if (currentValue === M.SheetValue.Hidden) Qt.callLater(modalLoader.unloadHidden)
                }
                sheetWidth: example.settings.sheetWidth
                detached: example.settings.detached
                showDivider: example.settings.showDivider
                headline: Text { text: example.title }
                navigationIcon: example.subpage ? back : null
                content: filters
                actions: buttons
                onDismissRequest: modalLoader.active = false
            }
        }
    }

    Component {
        id: back
        M.IconButton {
            objectName: "sideSheetBack"
            Accessible.name: "返回筛选"
            MaterialSymbol { text: example.settings.rtl ? "arrow_forward" : "arrow_back" }
            onClick: () => example.editing = false
        }
    }

    Component {
        id: filters
        Column {
            id: options
            spacing: 4
            M.FilledTonalButton {
                objectName: "sideSheetChooseCity"
                visible: example.settings.withBack && !example.editing
                width: options.width
                Text { text: "城市：" + (example.draft < 0 ? "不限" : example.trips[example.draft][0]) }
                onClick: () => example.editing = true
            }
            Repeater {
                model: example.settings.withBack && !example.editing ? 0
                    : example.settings.longContent ? example.trips.length : 3
                delegate: M.TextButton {
                    id: city
                    required property int index
                    objectName: "sideSheetCity-" + index
                    width: options.width
                    colors: example.draft === index ? M.ButtonDefaults.filledTonalButtonColors() : M.ButtonDefaults.textButtonColors()
                    Accessible.selected: example.draft === index
                    onClick: () => example.draft = index
                    Text { text: example.trips[city.index][0] }
                }
            }
        }
    }

    Component {
        id: buttons
        Row {
            spacing: 8
            M.TextButton {
                objectName: "sideSheetReset"
                Text { text: "重置" }
                onClick: () => example.draft = -1
            }
            M.Button {
                objectName: "sideSheetApply"
                Text { text: "应用" }
                onClick: () => example.apply()
            }
        }
    }
}
