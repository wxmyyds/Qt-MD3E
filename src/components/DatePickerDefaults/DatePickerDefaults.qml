pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    id: root

    readonly property real tonalElevation: 0
    readonly property real shape: Appearance.datePicker.modalRadius
    readonly property var yearRange: ({ first: 1900, last: 2100 })
    readonly property SelectableDates allDates: SelectableDates {}

    readonly property Component _colorsFactory: Component { DatePickerColors {} }
    readonly property Component _formatterFactory: Component { DatePickerFormatter {} }

    function colors(overrides = {}) {
        return _colorsFactory.createObject(null, overrides);
    }
    function dateFormatter() {
        return _formatterFactory.createObject(null);
    }

    component DatePickerTitle: Text {
        property int displayMode: DisplayMode.Picker
        text: displayMode === DisplayMode.Input ? qsTr("Select date") : qsTr("Select date")
        font.family: Typography.labelLarge.family
        font.pixelSize: Typography.labelLarge.pixelSize
        font.weight: Typography.labelLarge.weight
        color: Theme.colors.onSurfaceVariant
    }

    component DatePickerHeadline: Text {
        property var selectedDateMillis: null
        property int displayMode: DisplayMode.Picker
        property DatePickerFormatter dateFormatter: DatePickerDefaults.dateFormatter()
        property var locale: Qt.locale()
        text: {
            if (selectedDateMillis !== null && selectedDateMillis !== undefined)
                return dateFormatter.formatDate(selectedDateMillis, locale, false);
            return displayMode === DisplayMode.Input ? qsTr("Entered date") : qsTr("Select date");
        }
        font.family: Typography.headlineLarge.family
        font.pixelSize: Typography.headlineLarge.pixelSize
        font.weight: Typography.headlineLarge.weight
        color: Theme.colors.onSurfaceVariant
        elide: Text.ElideRight
    }
}
