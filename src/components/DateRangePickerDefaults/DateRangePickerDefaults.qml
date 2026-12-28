pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    component DateRangePickerTitle: Text {
        property int displayMode: DisplayMode.Picker
        text: qsTr("Select dates")
        font.family: Typography.labelLarge.family
        font.pixelSize: Typography.labelLarge.pixelSize
        font.weight: Typography.labelLarge.weight
        color: Theme.colors.onSurfaceVariant
    }

    component DateRangePickerHeadline: Text {
        property var selectedStartDateMillis: null
        property var selectedEndDateMillis: null
        property int displayMode: DisplayMode.Picker
        property DatePickerFormatter dateFormatter: DatePickerDefaults.dateFormatter()
        property var locale: Qt.locale()
        text: {
            const s = selectedStartDateMillis !== null && selectedStartDateMillis !== undefined
                ? dateFormatter.formatDate(selectedStartDateMillis, locale, false) : qsTr("Start date");
            const e = selectedEndDateMillis !== null && selectedEndDateMillis !== undefined
                ? dateFormatter.formatDate(selectedEndDateMillis, locale, false) : qsTr("End date");
            return s + " – " + e;
        }
        font.family: Typography.titleLarge.family
        font.pixelSize: Typography.titleLarge.pixelSize
        font.weight: Typography.titleLarge.weight
        color: Theme.colors.onSurfaceVariant
        elide: Text.ElideRight
    }
}
