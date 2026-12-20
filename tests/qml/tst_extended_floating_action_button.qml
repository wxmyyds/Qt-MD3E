import QtQuick
import QtTest
import MD3E.Components
import MD3E.Theme

Item {
    id: scene
    width: 580
    height: 240

    Component {
        id: factory
        ExtendedFloatingActionButton {
            x: 24
            y: 24
            text: "New document"
        }
    }

    TestCase {
        name: "ExtendedFloatingActionButton"
        when: windowShown

        function make(properties) {
            const fab = createTemporaryObject(factory, scene, properties);
            verify(fab !== null);
            return fab;
        }

        function cleanup() {
            mouseMove(scene, scene.width - 1, scene.height - 1);
            Theme.reset();
        }

        function test_sizes_data() {
            return [
                {tag: "small", height: 56, icon: 24, radius: 16, padding: 16, gap: 8, font: Typography.titleMedium},
                {tag: "medium", height: 80, icon: 28, radius: 20, padding: 26, gap: 12, font: Typography.titleLarge},
                {tag: "large", height: 96, icon: 36, radius: 28, padding: 28, gap: 16, font: Typography.headlineSmall}
            ];
        }

        function test_sizes(data) {
            const fab = make({size: data.tag, iconName: "add"});
            const label = findChild(fab, "extendedFabLabel");
            const icon = findChild(fab, "fabIcon");
            verify(fab.valid && fab.expanded && label.visible && icon.visible);
            compare(fab.height, data.height);
            compare(fab.effectiveRadius, data.radius);
            compare(icon.width, data.icon);
            compare(label.font.pixelSize, data.font.pixelSize);
            compare(label.font.weight, data.font.weight);
            compare(label.text, fab.text);
            compare(fab.width, 2 * data.padding + data.icon + data.gap + label.implicitWidth);
            compare(icon.x, data.padding);
            compare(label.mapToItem(fab, 0, 0).x, data.padding + data.icon + data.gap);
            fab.LayoutMirroring.enabled = true;
            compare(icon.x, fab.width - data.padding - data.icon);
            compare(label.mapToItem(fab, 0, 0).x, data.padding);
            fab.expanded = false;
            tryVerify(() => !label.visible && fab.width === data.height, 1000);
            compare(icon.x, (data.height - data.icon) / 2);
        }

        function test_textOnlyAndOverrides() {
            const fab = make({});
            const label = findChild(fab, "extendedFabLabel");
            compare(fab.size, "medium");
            compare(fab.variant, "primaryContainer");
            verify(!findChild(fab, "fabIcon").visible);
            fab.expanded = false;
            verify(fab.effectiveExpanded && fab.valid && label.visible);
            compare(fab.width, label.implicitWidth + 52);
            fab.fontSize = 18;
            compare(label.font.pixelSize, 18);
            fab.iconSize = 32;
            fab.iconName = "add";
            tryCompare(fab, "width", 80);
            compare(findChild(fab, "fabIcon").width, 32);
            fab.iconName = "";
            tryVerify(() => label.visible && fab.width === label.implicitWidth + 52);
            fab.text = "<b>New</b>";
            compare(label.textFormat, Text.PlainText);
            compare(fab.Accessible.name, fab.text);
        }

        function test_colors() {
            const fab = make({iconName: "add"});
            const icon = findChild(fab, "fabIcon");
            const label = findChild(fab, "extendedFabLabel");
            for (const dark of [true, false]) {
                Theme.setDark(dark);
                for (const variant of ["primary", "secondary", "tertiary", "primaryContainer", "secondaryContainer", "tertiaryContainer"]) {
                    fab.variant = variant;
                    compare(fab.defaultContainerColor, Theme.colors[variant]);
                    compare(label.color, Theme.colors["on" + variant[0].toUpperCase() + variant.slice(1)]);
                    compare(icon.color, label.color);
                    compare(fab.stateLayerColor, label.color);
                    compare(fab.rippleColor, label.color);
                }
            }
            fab.contentColor = "#123456";
            compare(label.color, "#123456");
            fab.enabled = false;
            compare(fab.fabElevation, 0);
            verify(label.color !== fab.contentColor);
            verify(!findChild(fab, "fabSurfaceRipple").enabled);
        }

        function test_initiallyCollapsed() {
            const fab = make({iconName: "add", expanded: false, size: "small"});
            const tip = findChild(fab, "fabTooltip");
            compare(fab.width, 56);
            verify(!findChild(fab, "extendedFabLabel").visible && !tip.visible);
            fab.forceActiveFocus(Qt.TabFocusReason);
            tryCompare(tip, "visible", true, 1500);
            compare(tip.y, fab.height + Appearance.fab.focusOffset + Appearance.fab.focusThickness + Appearance.tooltip.gap);
            fab.expanded = true;
            verify(!tip.visible && fab.activeFocus);
        }

        function test_focusAndReversal() {
            const fab = make({iconName: "add"});
            const tip = findChild(fab, "fabTooltip");
            const full = fab.width;
            let clicks = 0;
            fab.clicked.connect(() => ++clicks);
            fab.forceActiveFocus(Qt.TabFocusReason);
            verify(fab.visualFocus && findChild(fab, "fabSurfaceFocus").visible);
            compare(fab.Accessible.role, Accessible.Button);
            verify(findChild(fab, "fabIcon").Accessible.ignored);
            verify(findChild(fab, "extendedFabLabel").Accessible.ignored);
            verify(!tip.available);
            fab.expanded = false;
            tryVerify(() => fab.width < full && fab.width > fab.height);
            fab.expanded = true;
            tryCompare(fab, "width", full);
            verify(!tip.visible);
            fab.expanded = false;
            tryCompare(tip, "visible", true, 1500);
            compare(tip.text, fab.Accessible.name);
            verify(fab.activeFocus && fab.visualFocus);
            keyClick(Qt.Key_Space);
            keyClick(Qt.Key_Return);
            keyClick(Qt.Key_Enter);
            compare(clicks, 3);
            verify(!fab.checked && !fab.checkable && !fab.expanded);
            fab.expanded = true;
            verify(!tip.visible);
            tryCompare(fab, "width", full);
            verify(fab.activeFocus);
        }

        function test_pointerAndTouch() {
            const fab = make({iconName: "add"});
            const tip = findChild(fab, "fabTooltip");
            let clicks = 0;
            fab.clicked.connect(() => ++clicks);
            mouseMove(fab, 30, 30);
            tryCompare(fab, "fabElevation", 8);
            mousePress(fab);
            verify(fab.down && findChild(fab, "fabSurfaceRipple").active);
            compare(fab.fabElevation, 6);
            mouseRelease(fab);
            compare(clicks, 1);
            mouseMove(scene, scene.width - 1, scene.height - 1);
            fab.expanded = false;
            tryCompare(fab, "width", 80);
            const touch = touchEvent(fab);
            touch.press(0, fab, 30, 30).commit();
            tryCompare(tip, "visible", true, 2000);
            touch.release(0, fab, 30, 30).commit();
            compare(clicks, 1);
        }

        function test_invalid() {
            const fab = make({size: "fab"});
            verify(!fab.valid && !fab.visible && !fab.enabled);
            fab.size = "small";
            verify(fab.valid && fab.visible && fab.enabled);
            fab.variant = "surface";
            verify(!fab.valid && !fab.enabled);
            fab.variant = "primary";
            fab.forceActiveFocus(Qt.TabFocusReason);
            fab.text = "two\nlines";
            verify(!fab.visible && !fab.enabled && !fab.activeFocus);
            fab.text = "  ";
            verify(!fab.valid);
        }
    }
}
