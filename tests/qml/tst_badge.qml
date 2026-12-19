import QtQuick
import QtTest
import MD3E.Components
import MD3E.Theme

Item {
    id: scene
    width: 240
    height: 140

    Item { id: icon; x: 80; y: 40; height: 24; width: 24 }
    Component { id: factory; Badge { x: 20; y: 12 } }

    TestCase {
        name: "Badge"
        when: windowShown

        function make(properties) {
            const item = createTemporaryObject(factory, scene, properties);
            verify(item !== null);
            return item;
        }

        function cleanup() {
            icon.width = 24;
            icon.LayoutMirroring.enabled = false;
            Theme.reset();
        }

        function test_content_data() {
            return [
                { tag: "dot", value: undefined, text: "", width: 6 },
                { tag: "one", value: 1, text: "1", width: 16 },
                { tag: "count", value: 999, text: "999" },
                { tag: "overflow", value: 1000, text: "999+" },
                { tag: "status", value: "NEW", text: "NEW" },
                { tag: "wide", value: "未读消息", text: "未读消息", width: 34 },
                { tag: "plain", value: "<b>", text: "<b>" },
                { tag: "literalZero", value: "0", text: "0" }
            ];
        }

        function test_content(data) {
            const b = make({value: data.value});
            verify(b.valid && b.active && b.visible);
            verify(!b.activeFocusOnTab && b.Accessible.ignored);
            compare(b.displayText, data.text);
            compare(b.height, data.text ? 16 : 6);
            if (data.width !== undefined)
                compare(b.width, data.width);
            verify(b.width >= b.height && b.width <= 34);
            const surface = b.children[0];
            const label = surface.children[0];
            compare(surface.radius, b.height / 2);
            compare(label.text, data.text);
            compare(label.textFormat, Text.PlainText);
            compare(label.font.pixelSize, Typography.labelSmall.pixelSize);
            verify(label.contentWidth <= label.width + 1);
        }

        function test_hiddenAndInvalid() {
            const b = make({value: 0});
            verify(b.valid && !b.active && !b.visible);
            for (const invalid of [-1, 1.2, NaN, Infinity, true, null, {}, "", " ", "a\nb", "12345"]) {
                b.value = invalid;
                verify(!b.valid && !b.active && !b.visible, String(invalid));
                compare(b.displayText, "");
            }
            b.value = undefined;
            verify(b.valid && b.active && b.visible);
            compare(b.width, 6);
        }

        function test_placement() {
            const b = make({target: icon});
            compare(b.parent, icon);
            compare(b.x, 18);
            compare(b.y, 0);
            b.value = 8;
            compare(b.x, 12);
            compare(b.y, -2);
            b.value = 1200;
            compare(b.x, 12);
            icon.width = 32;
            compare(b.x, 20);
            icon.LayoutMirroring.enabled = true;
            compare(b.x + b.width, 12);
            b.value = undefined;
            compare(b.x, 0);
            b.target = null;
            compare(b.parent, scene);
            compare(b.x, 20);
            compare(b.y, 12);
        }

        function test_motionAndReversal() {
            const b = make({value: 999});
            const outgoingWidth = b.width;
            b.value = 0;
            verify(!b.active && b.visible);
            compare(b.width, outgoingWidth);
            compare(b.children[0].children[0].text, "999");
            tryCompare(b, "visible", false);
            tryCompare(b, "scale", 0);
            compare(b.opacity, 0);
            b.value = undefined;
            compare(b.width, 6);
            verify(b.active && b.visible);
            tryCompare(b, "scale", 1);
            compare(b.opacity, 1);
            // Repeated exits must not reuse the overshooting entry curve.
            let minimum = b.scale;
            const sample = () => { minimum = Math.min(minimum, b.scale); };
            b.scaleChanged.connect(sample);
            try {
                b.shown = false;
                tryCompare(b, "visible", false);
                tryCompare(b, "scale", 0);
                verify(minimum >= 0);
            } finally {
                b.scaleChanged.disconnect(sample);
            }
            b.shown = true;
            wait(35);
            b.shown = false;
            wait(35);
            b.shown = true;
            b.value = "NEW";
            tryCompare(b, "opacity", 1);
            tryCompare(b, "scale", 1);
            compare(b.displayText, "NEW");
            verify(b.active && b.visible);
        }

        function test_themeAndOverrides() {
            const b = make({value: 12});
            for (const dark of [false, true]) {
                Theme.setDark(dark);
                compare(b.children[0].color, Theme.colors.error);
                compare(b.children[0].children[0].color, Theme.colors.onError);
            }
            Theme.colors.error = "#007733";
            compare(b.containerColor.toString(), "#007733");
            b.containerColor = "#111111";
            b.contentColor = "#eeeeee";
            Theme.reset();
            compare(b.children[0].color.toString(), "#111111");
            compare(b.children[0].children[0].color.toString(), "#eeeeee");
            const previous = Appearance.badge.height;
            try {
                Appearance.badge.height = 20;
                compare(b.height, 20);
                compare(b.children[0].radius, 10);
            } finally {
                Appearance.badge.height = previous;
            }
        }
    }
}
