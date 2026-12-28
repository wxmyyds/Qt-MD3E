pragma Singleton
import QtQuick
import MD3E.Icons
import MD3E.Theme

QtObject {
    readonly property color containerColor: Theme.colors.surfaceContainerHigh
    readonly property color vibrantContainerColor: Theme.colors.surfaceContainer
    readonly property real shape: Appearance.shapes.extraLarge
    readonly property real minHeightForTimePicker: 300

    component Title: Text {
        property int displayMode: TimePickerDisplayMode.Picker
        text: displayMode === TimePickerDisplayMode.Input ? qsTr("Enter time") : qsTr("Select time")
        font.family: Typography.labelMedium.family
        font.pixelSize: Typography.labelMedium.pixelSize
        font.weight: Typography.labelMedium.weight
        color: Theme.colors.onSurfaceVariant
    }

    component DisplayModeToggle: IconButton {
        property int displayMode: TimePickerDisplayMode.Picker
        property var onDisplayModeChange: null
        Accessible.name: displayMode === TimePickerDisplayMode.Picker ? qsTr("Switch to text input") : qsTr("Switch to clock")
        onClick: () => {
            if (typeof onDisplayModeChange === "function")
                onDisplayModeChange();
        }
        MaterialSymbol {
            text: parent.displayMode === TimePickerDisplayMode.Picker ? "keyboard" : "schedule"
        }
    }

    component ScrollDisplayModeToggle: IconButton {
        property int displayMode: TimePickerDisplayMode.Scroll
        property var onDisplayModeChange: null
        Accessible.name: displayMode === TimePickerDisplayMode.Scroll ? qsTr("Switch to text input") : qsTr("Switch to scroll")
        onClick: () => {
            if (typeof onDisplayModeChange === "function")
                onDisplayModeChange();
        }
        MaterialSymbol {
            text: parent.displayMode === TimePickerDisplayMode.Scroll ? "keyboard" : "swipe_vertical"
        }
    }
}
