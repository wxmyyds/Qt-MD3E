import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery as G

Item {
    id: scene
    width: 1180
    height: 820

    G.Gallery {
        id: gallery
        anchors.fill: parent
        currentId: "Slider"
    }

    TestCase {
        name: "GallerySlider"
        when: windowShown

        function get(name, root) {
            const found = findChild(root || gallery, name);
            verify(found !== null, "Missing " + name);
            return found;
        }

        function init() {
            Theme.setThemeMode("light");
            gallery.currentId = "Slider";
            waitForRendering(gallery);
        }

        function choose(name) { get(name).click(); }

        function test_standardAndDiscreteControls() {
            const slider = get("galleryStandardSlider");
            const label = get("sliderVolumeLabel");
            verify(slider instanceof M.Slider && slider.state instanceof M.SliderState);
            slider.state.value = 60;
            compare(label.text, "60%");

            mousePress(slider, slider.width * 0.25, slider.height / 2);
            mouseRelease(slider, slider.width * 0.25, slider.height / 2);
            verify(slider.state.value < 35);
            compare(label.text, Math.round(slider.state.value) + "%");

            // Enable discrete stops and verify snapping.
            choose("slider-discrete");
            compare(slider.state.steps, 9);
            slider.forceActiveFocus(Qt.TabFocusReason);
            const before = slider.state.value;
            keyClick(Qt.Key_Right);
            compare(Math.round(slider.state.value - before), 10);

            // Reset discrete toggle.
            choose("slider-discrete");
            compare(slider.state.steps, 0);
        }

        function test_sizesAndInsetIcon() {
            const slider = get("galleryStandardSlider");
            choose("slider-size-medium");
            compare(slider.sliderSize, M.SliderDefaults.Medium);
            choose("slider-insetIcon");
            waitForRendering(slider);
            const icon = get("sliderInsetIcon", slider);
            compare(icon.visible, true);
            compare(icon.iconSize, 24);

            // Switching back to extraSmall hides the inset icon.
            choose("slider-size-extraSmall");
            waitForRendering(slider);
            compare(icon.visible, false);
            choose("slider-insetIcon");
        }

        function test_centeredRangeAndVertical() {
            const centered = get("galleryCenteredSlider");
            centered.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Right);
            verify(centered.state.value > 0);
            verify(get("sliderBalanceLabel").text.indexOf("右") === 0);

            const range = get("galleryRangeSlider");
            const rangeTrack = get("rangeTrackLoader", range).item;
            choose("slider-showStopIndicator");
            compare(rangeTrack._segments.stops.length, 0);
            choose("slider-showStopIndicator");
            compare(rangeTrack._segments.stops.length, 2);
            verify(range instanceof M.RangeSlider && range.state instanceof M.RangeSliderState);
            const beforeStart = range.state.activeRangeStart;
            const startThumb = get("rangeStartThumb", range);
            startThumb.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Right);
            verify(range.state.activeRangeStart > beforeStart);
            const beforeEnd = range.state.activeRangeEnd;
            get("rangeEndThumb", range).forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Left);
            verify(range.state.activeRangeEnd < beforeEnd);
            compare(get("sliderRangeLabel").text, Math.round(range.state.activeRangeStart) + " – " + Math.round(range.state.activeRangeEnd) + " Hz");

            const vertical = get("galleryVerticalSlider");
            verify(vertical instanceof M.VerticalSlider);
            const beforeLamp = vertical.state.value;
            vertical.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Up);
            verify(vertical.state.value > beforeLamp);
        }

        function test_disableAndRtl() {
            const slider = get("galleryStandardSlider");
            const prev = slider.state.value;
            choose("slider-enabled");
            compare(slider.enabled, false);
            verify(!get("rangeTrackLoader", get("galleryRangeSlider")).item.enabled);
            mouseClick(slider, slider.width * 0.9, slider.height / 2);
            compare(slider.state.value, prev);
            choose("slider-enabled");
            compare(slider.enabled, true);

            choose("slider-rtl");
            verify(slider.LayoutMirroring.enabled);
            slider.forceActiveFocus(Qt.TabFocusReason);
            const v0 = slider.state.value;
            keyClick(Qt.Key_Left);
            verify(slider.state.value > v0);
            choose("slider-rtl");
        }
    }
}
