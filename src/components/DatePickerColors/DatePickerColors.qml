import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    readonly property color _disabledInk: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.datePicker.disabledOpacity)

    property color containerColor: Theme.colors.surfaceContainerHigh
    property color titleContentColor: Theme.colors.onSurfaceVariant
    property color headlineContentColor: Theme.colors.onSurfaceVariant
    property color weekdayContentColor: Theme.colors.onSurface
    property color subheadContentColor: Theme.colors.onSurfaceVariant
    property color navigationContentColor: Theme.colors.onSurfaceVariant
    property color yearContentColor: Theme.colors.onSurfaceVariant
    property color disabledYearContentColor: _disabledInk
    property color currentYearContentColor: Theme.colors.primary
    property color selectedYearContentColor: Theme.colors.onPrimary
    property color disabledSelectedYearContentColor: _disabledInk
    property color selectedYearContainerColor: Theme.colors.primary
    property color disabledSelectedYearContainerColor: _disabledInk
    property color dayContentColor: Theme.colors.onSurface
    property color disabledDayContentColor: _disabledInk
    property color selectedDayContentColor: Theme.colors.onPrimary
    property color disabledSelectedDayContentColor: _disabledInk
    property color selectedDayContainerColor: Theme.colors.primary
    property color disabledSelectedDayContainerColor: _disabledInk
    property color todayContentColor: Theme.colors.primary
    property color todayDateBorderColor: Theme.colors.primary
    property color dayInSelectionRangeContentColor: Theme.colors.onSecondaryContainer
    property color dayInSelectionRangeContainerColor: Theme.colors.secondaryContainer
    property color dividerColor: Appearance.dividerColor
    property TextFieldColors dateTextFieldColors: OutlinedTextFieldDefaults.colors()

    function copy(overrides = {}) {
        const fields = [
            "containerColor", "titleContentColor", "headlineContentColor", "weekdayContentColor",
            "subheadContentColor", "navigationContentColor",
            "yearContentColor", "disabledYearContentColor", "currentYearContentColor",
            "selectedYearContentColor", "disabledSelectedYearContentColor",
            "selectedYearContainerColor", "disabledSelectedYearContainerColor",
            "dayContentColor", "disabledDayContentColor", "selectedDayContentColor",
            "disabledSelectedDayContentColor", "selectedDayContainerColor", "disabledSelectedDayContainerColor",
            "todayContentColor", "todayDateBorderColor",
            "dayInSelectionRangeContentColor", "dayInSelectionRangeContainerColor",
            "dividerColor", "dateTextFieldColors"
        ];
        const base = {};
        for (const f of fields) base[f] = root[f];
        return DatePickerDefaults.colors(Object.assign(base, overrides));
    }
}
