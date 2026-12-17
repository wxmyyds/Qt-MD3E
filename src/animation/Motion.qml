pragma Singleton
import QtQuick
import MD3E.Theme

// MD3E.Animation exposes the expressive motion tokens owned by
// MD3E.Theme's Appearance singleton. This optional module is a convenience
// entry point for applications that import motion tokens directly; disabling
// it does not affect Theme or Components.
QtObject {
    id: root

    readonly property QtObject curves: Appearance.curves
    readonly property QtObject durations: Appearance.durations
    readonly property QtObject animation: Appearance.animation
    readonly property QtObject interaction: Appearance.interaction
}
