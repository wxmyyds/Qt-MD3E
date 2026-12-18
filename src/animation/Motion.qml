pragma Singleton
import QtQuick
import MD3E.Theme

// Optional MD3E.Animation entry point that exposes the motion tokens owned by
// MD3E.Theme. Disabling this module does not affect Theme or Components.
QtObject {
    id: root

    readonly property QtObject curves: Appearance.curves
    readonly property QtObject durations: Appearance.durations
    readonly property QtObject animation: Appearance.animation
    readonly property QtObject interaction: Appearance.interaction
}
