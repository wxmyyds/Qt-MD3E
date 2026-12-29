pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

Item {
    width: 496
    height: 224
    Row {
        anchors.centerIn: parent
        spacing: 32
        Column {
            spacing: 12
            M.Slider {
                width: 352
                state: M.SliderState { value: 0.62 }
                sliderSize: M.SliderDefaults.Medium
                Accessible.name: "Brightness"
            }
            M.RangeSlider {
                width: 352
                state: M.RangeSliderState { startValue: 0.25; endValue: 0.78 }
                sliderSize: M.SliderDefaults.Small
                Accessible.name: "Price range"
            }
            M.Slider {
                width: 352
                state: M.SliderState { value: 0.4; steps: 9 }
                Accessible.name: "Contrast"
            }
        }
        M.VerticalSlider {
            height: 168
            state: M.SliderState { value: 0.62 }
            sliderSize: M.SliderDefaults.Small
            topToBottom: false
            Accessible.name: "Volume"
        }
    }
}
