import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 640
    height: 480

    property int changeCount: 0
    property int finishCount: 0
    property real lastValue: -1
    property real lastStart: -1
    property real lastEnd: -1

    Component {
        id: standardComp
        Item {
            width: 320; height: 120
            property alias slider: sl
            property alias sliderState: st
            M.SliderState { id: st; value: 50; valueRangeStart: 0; valueRangeEnd: 100 }
            M.Slider {
                id: sl
                anchors.centerIn: parent
                width: 240
                state: st
                Accessible.name: "Brightness"
                onValueChange: v => { scene.changeCount++; scene.lastValue = v; }
                onValueChangeFinished: scene.finishCount++
            }
        }
    }

    Component {
        id: discreteComp
        Item {
            width: 320; height: 120
            property alias slider: sl
            property alias sliderState: st
            M.SliderState { id: st; value: 20; steps: 4; valueRangeStart: 0; valueRangeEnd: 100 }
            M.Slider {
                id: sl
                anchors.centerIn: parent
                width: 240
                state: st
                showValueIndicator: true
                onValueChange: v => { scene.changeCount++; scene.lastValue = v; }
                onValueChangeFinished: scene.finishCount++
            }
        }
    }

    Component {
        id: centeredComp
        Item {
            width: 320; height: 120
            property alias slider: sl
            property alias sliderState: st
            M.SliderState { id: st; value: 0; valueRangeStart: -50; valueRangeEnd: 50 }
            M.Slider {
                id: sl
                anchors.centerIn: parent
                width: 240
                state: st
                track: M.SliderDefaults.CenteredTrack {
                    sliderState: st
                    enabled: sl.enabled
                    sliderSize: sl.sliderSize
                    colors: sl.colors
                }
                onValueChange: v => { scene.changeCount++; scene.lastValue = v; }
                onValueChangeFinished: scene.finishCount++
            }
        }
    }

    Component {
        id: verticalComp
        Item {
            width: 140; height: 320
            property alias slider: sl
            property alias sliderState: st
            M.SliderState { id: st; value: 25; valueRangeStart: 0; valueRangeEnd: 100 }
            M.VerticalSlider {
                id: sl
                anchors.centerIn: parent
                height: 240
                state: st
                onValueChange: v => { scene.changeCount++; scene.lastValue = v; }
                onValueChangeFinished: scene.finishCount++
            }
        }
    }

    Component {
        id: rangeComp
        Item {
            width: 360; height: 120
            property alias slider: sl
            property alias rangeState: st
            M.RangeSliderState { id: st; startValue: 20; endValue: 80; valueRangeStart: 0; valueRangeEnd: 100 }
            M.RangeSlider {
                id: sl
                anchors.centerIn: parent
                width: 260
                state: st
                showValueIndicator: true
                Accessible.name: "Price"
                onValueChange: (s, e) => { scene.changeCount++; scene.lastStart = s; scene.lastEnd = e; }
                onValueChangeFinished: scene.finishCount++
            }
        }
    }

    Component {
        id: sizedIconComp
        Item {
            width: 360; height: 160
            property alias slider: sl
            property alias sliderState: st
            property int sz: M.SliderDefaults.Medium
            property string iconName: "volume_up"
            M.SliderState { id: st; value: 60; valueRangeStart: 0; valueRangeEnd: 100 }
            M.Slider {
                id: sl
                anchors.centerIn: parent
                width: 260
                state: st
                sliderSize: parent.sz
                track: M.SliderDefaults.Track {
                    sliderState: st
                    enabled: sl.enabled
                    sliderSize: sl.sliderSize
                    colors: sl.colors
                    insetIcon: sl.parent.iconName
                }
            }
        }
    }

    TestCase {
        name: "Slider"
        when: windowShown

        function init() {
            scene.changeCount = 0;
            scene.finishCount = 0;
            scene.lastValue = -1;
            scene.lastStart = -1;
            scene.lastEnd = -1;
            Theme.darkMode = false;
        }

        function test_stateNormalizationAndSteps() {
            const host = createTemporaryObject(discreteComp, scene);
            verify(host !== null);
            const st = host.sliderState;
            compare(st.tickFractions.length, 6);
            compare(st.value, 20);
            st.value = 33;
            compare(st.value, 40);
            st.value = 150;
            compare(st.value, 100);
            st.value = -10;
            compare(st.value, 0);
            st.shouldAutoSnap = false;
            st.value = 33;
            compare(st.value, 33);
        }

        function test_standardDragAndTap() {
            const host = createTemporaryObject(standardComp, scene);
            const sl = host.slider, st = host.sliderState;
            waitForRendering(sl);
            const focusHost = findChild(sl, "sliderFocusHost");
            verify(focusHost !== null);
            compare(focusHost.Accessible.role, Accessible.Slider);
            compare(focusHost.Accessible.name, "Brightness");
            compare(sl.implicitHeight, 48);

            // Click near 75% of track — mouse interaction must NOT show keyboard focus ring.
            const ring = findChild(sl, "sliderFocusRing");
            verify(ring !== null);
            mousePress(sl, sl.width * 0.75, sl.height / 2);
            verify(st.isDragging);
            compare(ring.visible, false);
            const handle = findChild(sl, "sliderHandle");
            verify(handle !== null);
            tryCompare(handle, "width", Appearance.slider.activeHandleWidth);
            mouseMove(sl, sl.width * 0.9, sl.height / 2);
            mouseRelease(sl, sl.width * 0.9, sl.height / 2);
            verify(!st.isDragging);
            compare(ring.visible, false);
            verify(st.value > 80);
            verify(scene.changeCount > 0);
            compare(scene.finishCount, 1);
            tryCompare(handle, "width", Appearance.slider.handleWidth);
        }

        function test_keyboardNavigationAndFocusRing() {
            const host = createTemporaryObject(discreteComp, scene);
            const sl = host.slider, st = host.sliderState;
            waitForRendering(sl);

            sl.forceActiveFocus(Qt.TabFocusReason);
            verify(sl.activeFocus);
            const ring = findChild(sl, "sliderFocusRing");
            verify(ring !== null);
            tryCompare(ring, "visible", true);

            const bubble = findChild(sl, "sliderValueIndicator");
            verify(bubble !== null);
            tryCompare(bubble, "shown", true);

            keyClick(Qt.Key_Right);
            compare(st.value, 40);
            compare(scene.finishCount, 1);

            keyClick(Qt.Key_End);
            compare(st.value, 100);
            keyClick(Qt.Key_Home);
            compare(st.value, 0);

            // Disabled slider ignores input and hides focus ring.
            sl.enabled = false;
            keyClick(Qt.Key_Right);
            compare(st.value, 0);
            compare(ring.visible, false);
        }

        function test_rtlReversesDirection() {
            const host = createTemporaryObject(standardComp, scene);
            const sl = host.slider, st = host.sliderState;
            sl.LayoutMirroring.enabled = true;
            waitForRendering(sl);
            st.value = 50;
            sl.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Left);
            verify(st.value > 50);
            keyClick(Qt.Key_Right);
            fuzzyCompare(st.value, 50, 0.01);
        }

        function test_centeredTrack() {
            const host = createTemporaryObject(centeredComp, scene);
            const sl = host.slider, st = host.sliderState;
            waitForRendering(sl);
            compare(st.value, 0);
            fuzzyCompare(st.coercedValueAsFraction, 0.5, 0.001);
            st.value = -25;
            fuzzyCompare(st.coercedValueAsFraction, 0.25, 0.001);
            st.value = 25;
            fuzzyCompare(st.coercedValueAsFraction, 0.75, 0.001);
        }

        function test_verticalSlider() {
            const host = createTemporaryObject(verticalComp, scene);
            const sl = host.slider, st = host.sliderState;
            waitForRendering(sl);
            compare(sl.vertical, true);
            compare(sl.topToBottom, false);

            // Up increases when topToBottom is false (0 at bottom).
            sl.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Up);
            verify(st.value > 25);

            // Drag towards top increases value.
            mousePress(sl, sl.width / 2, sl.height * 0.2);
            mouseRelease(sl, sl.width / 2, sl.height * 0.2);
            verify(st.value > 65);
        }

        function test_rangeSliderNonCrossingAndSingleBubble() {
            const host = createTemporaryObject(rangeComp, scene);
            const sl = host.slider, st = host.rangeState;
            waitForRendering(sl);
            compare(st.startValue, 20);
            compare(st.endValue, 80);

            // Programmatic clamping prevents crossing.
            st.startValue = 95;
            compare(st.startValue, 80);
            st.startValue = 20;
            st.endValue = 5;
            compare(st.endValue, 20);
            st.endValue = 80;

            // Drag start thumb rightwards, cannot cross endValue; mouse must not show focus ring.
            const bubble = findChild(sl, "rangeValueIndicator");
            const startRing = findChild(findChild(sl, "rangeStartSlot"), "sliderFocusRing");
            verify(startRing !== null);
            mousePress(sl, sl.width * 0.2, sl.height / 2);
            verify(st.isDragging);
            verify(bubble.shown);
            compare(startRing.visible, false);
            mouseMove(sl, sl.width * 0.95, sl.height / 2);
            mouseRelease(sl, sl.width * 0.95, sl.height / 2);
            compare(startRing.visible, false);
            fuzzyCompare(st.startValue, 80, 0.5);
            compare(st.endValue, 80);

            // Keyboard focus on end thumb moves endValue independently.
            st.startValue = 20;
            st.endValue = 60;
            const endFocus = findChild(sl, "rangeEndThumb");
            verify(endFocus !== null);
            endFocus.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Right);
            verify(st.endValue > 60);
            verify(bubble.shown);
        }

        function test_sizesAndInsetIcon() {
            const host = createTemporaryObject(sizedIconComp, scene);
            const sl = host.slider, st = host.sliderState;
            waitForRendering(sl);
            const icon = findChild(sl, "sliderInsetIcon");
            verify(icon !== null);
            compare(icon.visible, true);
            compare(icon.iconSize, 24);
            // At value 0, icon moves to inactive track and remains visible.
            st.value = 0;
            waitForRendering(sl);
            compare(icon.visible, true);

            // XS hides inset icon (M3 rule: no inset icon below 40 dp track).
            host.sz = M.SliderDefaults.XSmall;
            waitForRendering(sl);
            compare(icon.visible, false);

            // XL uses 96 dp track, 108 dp handle, 32 dp icon.
            host.sz = M.SliderDefaults.XLarge;
            waitForRendering(sl);
            compare(sl.implicitHeight, 108);
            compare(icon.visible, true);
            compare(icon.iconSize, 32);
        }
    }
}
