pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    id: root

    enum Size {
        XSmall = 0,
        Small = 1,
        Medium = 2,
        Large = 3,
        XLarge = 4
    }

    readonly property real trackStopIndicatorSize: Appearance.slider.stopSize
    readonly property real tickSize: Appearance.slider.stopSize

    readonly property Component _colorsFactory: Component { SliderColors {} }

    function colors(overrides = {}) {
        return _colorsFactory.createObject(null, overrides);
    }

    component Thumb: SliderThumb {}
    component Track: SliderTrack {}
    component CenteredTrack: SliderTrack {
        centered: true
    }
    component ValueIndicator: SliderValueIndicator {}
}
