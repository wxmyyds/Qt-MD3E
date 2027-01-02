import QtQuick
import QtTest
import "../support"
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

Rectangle {
    id: scene
    width: 360; height: 180
    color: Theme.colors.surface
    Component {
        id: fixture
        M.Switch {
            id: control
            x: 80; y: 60
            property bool value: false
            property bool accept: true
            property bool rtl: false
            property int calls: 0
            property bool requested: false
            LayoutMirroring.enabled: rtl
            Accessible.name: "Sound"
            checked: value
            onCheckedChange: next => {
                calls++;
                requested = next;
                if (accept) value = next;
            }
            interactionSource: QtObject {
                property bool hovered: false
                property bool focused: false
                property bool pressed: false
            }
        }
    }
    Component {
        id: symbol
        MaterialSymbol { objectName: "mark"; text: "check" }
    }
    WindowCapture { id: capture }

    TestCase {
        name: "Switch"
        when: windowShown
        function init() { mouseMove(scene, 5, 5); }
        function cleanup() { Theme.reset(); }
        function make(props = {}) { return createTemporaryObject(fixture, scene, props); }
        function part(sw, name) {
            const item = findChild(sw, "switch" + name);
            verify(!!item, name);
            return item;
        }
        function center(sw) {
            const thumb = part(sw, "Thumb");
            return thumb.mapToItem(sw, thumb.width / 2, 0).x;
        }
        function test_geometry_data() { return [{tag:"light"}, {tag:"dark"}]; }
        function test_geometry(data) {
            Theme.setThemeMode(data.tag);
            const sw = make(), t = part(sw, "Track"), h = part(sw, "Thumb");
            compare(sw.width, 52); compare(sw.height, 48);
            compare(t.width, 52); compare(t.height, 32); compare(t.radius, 16);
            const outline = part(sw, "Outline");
            compare(outline.border.width, 2); compare(outline.border.color, Theme.colors.outline);
            compare(t.color, Theme.colors.surfaceContainerHighest);
            compare(h.width, 16); compare(center(sw), 16);
            compare(h.color, Theme.colors.outline);
            compare(part(sw, "State").width, 40);
            sw.value = true;
            compare(center(sw), 16);
            compare(h.width, 16);
            tryVerify(() => center(sw) > 16 && h.width > 16 && h.width < 24);
            tryCompare(h, "width", 24);
            tryCompare(t, "color", Theme.colors.primary);
            compare(outline.border.color.a, 0); compare(h.color, Theme.colors.onPrimary);
            compare(center(sw), 36);
            sw.thumbContent = symbol;
            const mark = findChild(sw, "mark");
            compare(mark.iconSize, M.SwitchDefaults.iconSize);
            compare(mark.width, 16); compare(mark.color.toString(), sw.colors.checkedIconColor.toString());
            sw.value = false;
            compare(center(sw), 36);
            tryVerify(() => center(sw) === 16);
            compare(h.width, 24);
            tryVerify(() => mark.color.toString() === sw.colors.uncheckedIconColor.toString());
            sw.enabled = false;
            tryCompare(h, "color", sw.colors.disabledUncheckedThumbColor);
            compare(t.color, sw.colors.disabledUncheckedTrackColor);
            // MaterialSymbol is Text, whose glyph colors are quantized to 8-bit channels.
            compare(mark.color.toString(), sw.colors.disabledUncheckedIconColor.toString());
            sw.value = true;
            compare(h.color, Theme.colors.surface);
            compare(t.color, sw.colors.disabledCheckedTrackColor);
            compare(mark.color.toString(), sw.colors.disabledCheckedIconColor.toString());
        }
        function test_continuousGeometry() {
            const sw = make(), thumb = part(sw, "Thumb");
            const track = part(sw, "Track");
            for (const next of [true, false]) {
                sw.value = next;
                let moving = false, overshoot = false;
                const start = Date.now();
                do {
                    wait(8);
                    const p = thumb.mapToItem(track, thumb.width / 2, thumb.height / 2);
                    fuzzyCompare(p.y, 16, 0.001);
                    // Both coordinates use the same FastSpatial response, even on rebound.
                    fuzzyCompare(p.x, 16 + (thumb.width - 16) * 2.5, 0.01);
                    if (p.x > 16 && p.x < 36) moving = true;
                    if (next ? p.x > 36 : p.x < 16) overshoot = true;
                } while (Date.now() - start < Appearance.switchControl.spatialMotion.duration + 50);
                verify(moving && overshoot);
                tryVerify(() => center(sw) === (next ? 36 : 16));
            }
        }
        function test_outlineTransition() {
            // Even as the outline fades, the outside two pixels must cover the backdrop.
            const sw = make({ colors: M.SwitchDefaults.colors({
                checkedTrackColor: "red", uncheckedTrackColor: "red", uncheckedBorderColor: "red"
            }) });
            const track = part(sw, "Track");
            waitForRendering(sw);
            sw.value = true;
            tryVerify(() => track.outline.a > 0 && track.outline.a < 0.85);
            const pixel = capture.pixel(grabImage(capture), sw, sw.width / 2, 9);
            verify(pixel.g < 0.01 && pixel.b < 0.01 && pixel.a > 0.99, pixel.toString());
        }
        function test_controlled() {
            const sw = make({accept:false}), input = part(sw, "Input");
            mouseClick(sw); mouseClick(sw);
            compare(sw.calls, 2); verify(sw.requested && !sw.checked && !input.checked);
            sw.value = true;
            verify(input.checked && input.Accessible.checked);
            compare(input.Accessible.name, "Sound");
            sw.accept = true;
            mouseClick(sw);
            verify(!sw.checked && !sw.requested);
            sw.value = true;
            verify(input.checked);
            compare(sw.calls, 3);
        }
        function test_interactions() {
            const sw = make(), input = part(sw, "Input"), ring = part(sw, "Focus");
            const source = sw.interactionSource, h = part(sw, "Thumb");
            mouseMove(sw, 15, 22);
            tryVerify(() => source.hovered);
            tryCompare(h, "color", Theme.colors.onSurfaceVariant);
            compare(part(sw, "State").activeOpacity, 0.08);
            input.forceActiveFocus(Qt.TabFocusReason);
            verify(ring.visible && source.focused);
            compare(ring.width, 62); compare(ring.border.width, 3);
            compare(ring.border.color, Theme.colors.secondary);
            for (const key of [Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space]) {
                const before = sw.checked;
                keyClick(key);
                verify(sw.checked !== before && ring.visible);
            }
            mousePress(sw);
            verify(!ring.visible && !source.focused && source.pressed);
            verify(part(sw, "Ripple").active);
            tryVerify(() => h.width > 16);
            tryCompare(h, "width", 28);
            mouseRelease(sw);
            verify(!ring.visible && !source.pressed);
            compare(sw.calls, 4);
            tryCompare(h, "width", 16);
            tryVerify(() => !part(sw, "Ripple").active);
        }
        function test_drag_data() { return [{tag:"ltr", rtl:false}, {tag:"rtl", rtl:true}]; }
        function test_drag(data) {
            const sw = make({rtl:data.rtl});
            const from = data.rtl ? 36 : 16, to = 52 - from;
            compare(center(sw), from);
            mousePress(sw, from, 24);
            mouseMove(sw, to, 24, 20);
            mouseMove(sw, 26, 24, 20);
            fuzzyCompare(center(sw), 26, 1);
            verify(!sw.checked && !sw.calls);
            mouseMove(sw, to, 24, 20);
            mouseRelease(sw, to, 24);
            verify(sw.checked); compare(sw.calls, 1);
            tryVerify(() => center(sw) === to);
            mousePress(sw, to, 24);
            mouseMove(sw, from, 24, 20);
            mouseMove(sw, to, 24, 20);
            mouseRelease(sw, to, 24);
            compare(sw.calls, 1);
            verify(sw.checked);
        }
        function test_finalDragPosition() {
            const sw = make();
            mousePress(sw, 16, 24);
            mouseMove(sw, 40, 24, 20);
            verify(center(sw) > 26);
            mouseRelease(sw, 12, 24);
            compare(sw.calls, 0);
            verify(!sw.checked);
            const touch = touchEvent(sw);
            touch.press(0, sw, 16, 24).commit();
            touch.move(0, sw, 40, 24).commit();
            tryVerify(() => center(sw) > 26);
            touch.release(0, sw, 12, 24).commit();
            tryVerify(() => !sw.interactionSource.pressed);
            compare(sw.calls, 0);
            tryVerify(() => center(sw) === 16);
        }
        function test_repeatDragAfterCancel_data() {
            return [{tag: "hidden", flag: "visible"}, {tag: "disabled", flag: "enabled"}];
        }
        function test_repeatDragAfterCancel(data) {
            const sw = make();
            mousePress(sw, 16, 24);
            mouseMove(sw, 40, 24, 20);
            const dragged = center(sw);
            verify(dragged > 26);
            sw[data.flag] = false;
            mouseRelease(sw, 40, 24);
            sw[data.flag] = true;
            tryVerify(() => center(sw) === 16);
            mousePress(sw, 16, 24);
            compare(center(sw), 16);
            mouseMove(sw, 40, 24, 20);
            const repeated = center(sw);
            compare(sw.calls, 0);
            mouseRelease(sw, 40, 24);
            compare(sw.calls, 1);
            verify(sw.checked);
            compare(repeated, dragged);
            tryVerify(() => center(sw) === 36);
        }
        function test_cancelAndRapid() {
            const sw = make(), h = part(sw, "Thumb");
            mousePress(sw, 16, 24); mouseMove(sw, 40, 24, 20);
            sw.enabled = false;
            mouseRelease(sw, 40, 24);
            mouseClick(sw);
            compare(sw.calls, 0);
            verify(!sw.interactionSource.pressed && !part(sw, "Ripple").active);
            sw.enabled = true;
            tryVerify(() => center(sw) === 16);
            for (let n = 0; n < 5; ++n) { mouseClick(sw); wait(20); }
            compare(sw.calls, 5);
            tryCompare(h, "width", 24);
            tryVerify(() => center(sw) === 36);
            sw.value = false;
            wait(50); sw.enabled = false;
            tryCompare(h, "width", 16);
            compare(h.color, sw.colors.disabledUncheckedThumbColor);
            sw.enabled = true;
            mouseClick(sw); verify(sw.checked);
        }
        function test_touch() {
            const sw = make();
            const touch = touchEvent(sw);
            touch.press(0, sw, 12, 24).commit();
            tryCompare(part(sw, "Thumb"), "width", 28);
            touch.move(0, sw, 32, 24).commit();
            touch.move(0, sw, 42, 24).commit();
            touch.release(0, sw, 42, 24).commit();
            tryCompare(sw, "calls", 1);
            verify(sw.checked && !part(sw, "Focus").visible);
        }
        function test_passive() {
            const sw = make({onCheckedChange:null});
            compare(sw.height, 32); verify(!part(sw, "Input").visible);
            mouseClick(sw); verify(!sw.checked);
            sw.interactionSource.pressed = true;
            compare(part(sw, "Thumb").width, 28);
            sw.interactionSource.pressed = false;
            sw.interactionSource.focused = true;
            verify(part(sw, "Focus").visible);
        }
        function test_colors() {
            const colors = M.SwitchDefaults.colors({checkedTrackColor:"red"});
            verify(colors instanceof M.SwitchColors);
            const copy = colors.copy({uncheckedBorderColor:"blue"});
            verify(copy !== colors);
            compare(copy.checkedTrackColor, "#ff0000");
            compare(copy.uncheckedBorderColor, "#0000ff");
            compare(colors.uncheckedBorderColor, Theme.colors.outline);
            const sw = make({colors:copy, value:true});
            compare(part(sw, "Track").color, "#ff0000");
            sw.value = false;
            tryCompare(part(sw, "Outline").border, "color", Qt.rgba(0,0,1,1));
        }
    }
}
