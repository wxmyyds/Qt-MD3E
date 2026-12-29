pragma Singleton
import QtQuick

// Material 3 type scale. Every style uses the UI family from Fonts so changing
// that family updates the whole scale.
QtObject {
    id: root

    readonly property QtObject displayLarge: QtObject {
        readonly property string family: Fonts.ui
        readonly property int pixelSize: 57
        readonly property int lineHeight: 64
        readonly property int weight: Font.Normal
        readonly property real letterSpacing: -0.25
    }
    readonly property QtObject displayMedium: QtObject {
        readonly property string family: Fonts.ui
        readonly property int pixelSize: 45
        readonly property int lineHeight: 52
        readonly property int weight: Font.Normal
        readonly property real letterSpacing: 0
    }
    readonly property QtObject displaySmall: QtObject {
        readonly property string family: Fonts.ui
        readonly property int pixelSize: 36
        readonly property int lineHeight: 44
        readonly property int weight: Font.Normal
        readonly property real letterSpacing: 0
    }
    readonly property QtObject headlineLarge: QtObject {
        readonly property string family: Fonts.ui
        readonly property int pixelSize: 32
        readonly property int lineHeight: 40
        readonly property int weight: Font.Normal
        readonly property real letterSpacing: 0
    }
    readonly property QtObject headlineMedium: QtObject {
        readonly property string family: Fonts.ui
        readonly property int pixelSize: 28
        readonly property int lineHeight: 36
        readonly property int weight: Font.Normal
        readonly property real letterSpacing: 0
    }
    readonly property QtObject headlineSmall: QtObject {
        readonly property string family: Fonts.ui
        readonly property int pixelSize: 24
        readonly property int lineHeight: 32
        readonly property int weight: Font.Normal
        readonly property real letterSpacing: 0
    }
    readonly property QtObject titleLarge: QtObject {
        readonly property string family: Fonts.ui
        readonly property int pixelSize: 22
        readonly property int lineHeight: 28
        readonly property int weight: Font.Normal
        readonly property real letterSpacing: 0
    }
    readonly property QtObject titleMedium: QtObject {
        readonly property string family: Fonts.ui
        readonly property int pixelSize: 16
        readonly property int lineHeight: 24
        readonly property int weight: Font.Medium
        readonly property real letterSpacing: 0.15
    }
    readonly property QtObject titleSmall: QtObject {
        readonly property string family: Fonts.ui
        readonly property int pixelSize: 14
        readonly property int lineHeight: 20
        readonly property int weight: Font.Medium
        readonly property real letterSpacing: 0.1
    }
    readonly property QtObject bodyLarge: QtObject {
        readonly property string family: Fonts.ui
        readonly property int pixelSize: 16
        readonly property int lineHeight: 24
        readonly property int weight: Font.Normal
        readonly property real letterSpacing: 0.5
    }
    readonly property QtObject bodyMedium: QtObject {
        readonly property string family: Fonts.ui
        readonly property int pixelSize: 14
        readonly property int lineHeight: 20
        readonly property int weight: Font.Normal
        readonly property real letterSpacing: 0.25
    }
    readonly property QtObject bodySmall: QtObject {
        readonly property string family: Fonts.ui
        readonly property int pixelSize: 12
        readonly property int lineHeight: 16
        readonly property int weight: Font.Normal
        readonly property real letterSpacing: 0.4
    }
    readonly property QtObject labelLarge: QtObject {
        readonly property string family: Fonts.ui
        readonly property int pixelSize: 14
        readonly property int lineHeight: 20
        readonly property int weight: Font.Medium
        readonly property real letterSpacing: 0.1
    }
    readonly property QtObject labelMedium: QtObject {
        readonly property string family: Fonts.ui
        readonly property int pixelSize: 12
        readonly property int lineHeight: 16
        readonly property int weight: Font.Medium
        readonly property real letterSpacing: 0.5
    }
    readonly property QtObject labelSmall: QtObject {
        readonly property string family: Fonts.ui
        readonly property int pixelSize: 11
        readonly property int lineHeight: 16
        readonly property int weight: Font.Medium
        readonly property real letterSpacing: 0.5
    }
}
