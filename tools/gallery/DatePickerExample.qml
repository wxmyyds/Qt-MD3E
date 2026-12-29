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
    required property color backdrop
    readonly property bool docked: settings.variant === "docked"
    readonly property bool range: !docked && settings.range
    readonly property bool input: settings.variant === "input"
    readonly property int year: new Date().getFullYear()
    readonly property var locale: Qt.locale(settings.english ? "en_US" : "zh_CN")
    readonly property var years: settings.bounded ? ({first: year, last: year}) : ({first: 1900, last: 2100})
    property var startDate: Date.UTC(year, 0, 1)
    property var endDate: null
    spacing: 16

    function isoDate(value) {
        return value === null ? "" : new Date(value).toISOString().slice(0, 10);
    }
    function clear() {
        startDate = null;
        endDate = null;
    }
    onRangeChanged: endDate = null
    onYearsChanged: {
        if (settings.bounded && [startDate, endDate].some(ms => ms !== null && new Date(ms).getUTCFullYear() !== year))
            clear();
    }
    component Label: Text {
        color: Theme.colors.onSurface
        font.family: Typography.bodyLarge.family
        font.pixelSize: Typography.bodyLarge.pixelSize
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }
    Label {
        color: Theme.colors.onSurfaceVariant
        text: example.docked ? "点击日历图标，在日期栏下方选择日期。"
            : example.range ? "选择起止日期，或切换到手动输入。向下滚动可跨月选择。"
            : "点击年月选择年份，或使用编辑图标切换到手动输入。"
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 144
        radius: 24
        color: example.backdrop
        M.OutlinedTextField {
            id: field
            objectName: "dateField"
            anchors.centerIn: parent
            width: Math.min(280, parent.width - 32)
            visible: example.docked
            enabled: example.settings.enabled
            readOnly: true
            lineLimits: M.TextFieldLineLimits.SingleLine
            LayoutMirroring.enabled: example.settings.rtl
            label: Text { text: "活动日期" }
            state: QtObject {
                property string text: {
                    if (example.startDate === null) return "";
                    const [year, month, day] = example.isoDate(example.startDate).split("-");
                    return example.settings.english ? `${month}/${day}/${year}` : `${year}/${month}/${day}`;
                }
            }
            trailingIcon: M.IconButton {
                objectName: "dateOpen"
                Accessible.name: "选择日期"
                onClick: () => dock.open()
                MaterialSymbol { text: "calendar_today" }
            }
        }
        M.FilledTonalButton {
            objectName: "openDatePicker"
            anchors.centerIn: parent
            visible: !example.docked
            enabled: example.settings.enabled
            onClick: () => dialog.visibleInOverlay = true
            MaterialSymbol { text: example.input ? "edit" : "calendar_today" }
            Text { text: example.input ? "输入日期" : "选择日期" }
        }
    }

    Component {
        id: singleView
        M.DatePicker {
            objectName: "currentDatePicker"
            LayoutMirroring.enabled: example.settings.rtl
            colors: example.docked ? M.DatePickerDefaults.colors({ containerColor: "transparent" })
                                   : M.DatePickerDefaults.colors()
            state: M.DatePickerState {
                initialSelectedDateMillis: example.startDate
                initialDisplayMode: example.input ? M.DisplayMode.Input : M.DisplayMode.Picker
                yearRange: example.years
                locale: example.locale
            }
        }
    }
    Component {
        id: rangeView
        M.DateRangePicker {
            objectName: "currentDatePicker"
            LayoutMirroring.enabled: example.settings.rtl
            state: M.DateRangePickerState {
                initialSelectedStartDateMillis: example.startDate
                initialSelectedEndDateMillis: example.endDate
                initialDisplayMode: example.input ? M.DisplayMode.Input : M.DisplayMode.Picker
                yearRange: example.years
                locale: example.locale
            }
        }
    }
    Popup {
        id: dock
        objectName: "datePanel"
        parent: field
        y: field.height + 4
        x: example.settings.rtl ? field.width - width : 0
        width: Math.min(360, example.Window.width - 16)
        height: Math.min(dockedPicker.implicitHeight + actions.height + 8,
                         Math.max(0, example.Window.height - field.mapToItem(null, 0, y).y - 8))
        margins: 8
        padding: 0
        focus: true
        onOpened: pages.contentY = 0
        background: Rectangle { radius: Appearance.datePicker.dockedRadius; color: Theme.colors.surfaceContainerHigh }
        contentItem: ColumnLayout {
            spacing: 0
            Flickable {
                id: pages
                objectName: "datePages"
                Layout.fillWidth: true
                Layout.fillHeight: true
                contentWidth: width
                contentHeight: dockedPicker.implicitHeight
                clip: true
                Loader {
                    id: dockedPicker
                    width: parent.width
                    active: dock.visible
                    sourceComponent: singleView
                }
            }
            Row {
                id: actions
                Layout.alignment: Qt.AlignRight
                Layout.rightMargin: 12
                Layout.bottomMargin: 8
                spacing: 8
                M.TextButton {
                    objectName: "dateCancel"
                    onClick: () => dock.close()
                    Text { text: "取消" }
                }
                M.TextButton {
                    objectName: "dateConfirm"
                    enabled: dockedPicker.item?.state.selectedDateMillis != null
                    onClick: () => {
                        example.startDate = dockedPicker.item.state.selectedDateMillis;
                        dock.close();
                    }
                    Text { text: "确定" }
                }
            }
        }
    }
    M.DatePickerDialog {
        id: dialog
        objectName: "datePickerDialog"
        confirmButton: M.TextButton {
            objectName: "dateConfirm"
            enabled: example.range ? modalPicker.item?.state.selectedStartDateMillis != null && modalPicker.item?.state.selectedEndDateMillis != null
                                   : modalPicker.item?.state.selectedDateMillis != null
            onClick: () => {
                const state = modalPicker.item.state;
                example.startDate = example.range ? state.selectedStartDateMillis : state.selectedDateMillis;
                example.endDate = example.range ? state.selectedEndDateMillis : null;
                dialog.visibleInOverlay = false;
            }
            Text { text: "确定" }
        }
        dismissButton: M.TextButton {
            objectName: "dateCancel"
            onClick: () => dialog.visibleInOverlay = false
            Text { text: "取消" }
        }
        Loader {
            id: modalPicker
            active: dialog.visibleInOverlay
            sourceComponent: example.range ? rangeView : singleView
        }
    }
    Label {
        objectName: "dateResult"
        text: "已提交：" + (example.isoDate(example.startDate) || "未选择")
            + (example.range && example.endDate !== null ? " 至 " + example.isoDate(example.endDate) : "")
    }
    M.TextButton {
        objectName: "dateClear"
        enabled: example.settings.enabled && example.startDate !== null
        onClick: () => example.clear()
        Text { text: "清空日期" }
    }
}
