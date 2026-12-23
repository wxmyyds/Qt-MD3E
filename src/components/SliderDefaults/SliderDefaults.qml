import QtQuick

QtObject {
    enum Size {
        XSmall = 0,
        Small = 1,
        Medium = 2,
        Large = 3,
        XLarge = 4
    }

    component Colors: SliderColors {}
    component Thumb: SliderThumb {}
    component Track: SliderTrack {}
    component CenteredTrack: SliderTrack {
        centered: true
    }
    component ValueIndicator: SliderValueIndicator {}
}
