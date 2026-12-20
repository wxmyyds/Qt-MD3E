import QtQuick
import QtTest
import MD3E.Components
import MD3E.Theme

Item {
    id: scene
    width: 500
    height: 220

    Component {
        id: factory
        FloatingActionButton {
            x: 20
            y: 20
            text: "Create document"
            iconName: "add"
        }
    }

    TestCase {
        name: "FloatingActionButton"
        when: windowShown

        function make(properties) {
            const fab = createTemporaryObject(factory, scene, properties);
            verify(fab !== null);
            return fab;
        }

        function cleanup() {
            Theme.reset();
        }

        function test_defaultsAndSizes_data() {
            return [
                {tag: "fab", height: 56, icon: 24, radius: 16},
                {tag: "medium", height: 80, icon: 28, radius: 20},
                {tag: "large", height: 96, icon: 36, radius: 28}
            ];
        }

        function test_defaultsAndSizes(data) {
            const fab = make({size: data.tag});
            compare(fab.valid, true);
            compare(fab.size, data.tag);
            compare(fab.implicitWidth, data.height);
            compare(fab.implicitHeight, data.height);
            compare(fab.width, data.height);
            compare(fab.height, data.height);
            compare(fab.effectiveIconSize, data.icon);
            compare(fab.effectiveRadius, data.radius);
            compare(fab.checkable, false);
            compare(fab.checked, false);
            compare(fab.Accessible.name, fab.text);
            verify(fab.enabled);
            compare(fab.fabElevation, 6);
            verify(findChild(fab, "fabShadow") !== null);
            compare(findChild(fab, "fabIcon").text, "add");
            compare(findChild(fab, "fabIcon").fill, 1);
        }

        function test_colorStyles_data() {
            return [
                {tag: "primaryContainer", container: "primaryContainer", content: "onPrimaryContainer"},
                {tag: "secondaryContainer", container: "secondaryContainer", content: "onSecondaryContainer"},
                {tag: "tertiaryContainer", container: "tertiaryContainer", content: "onTertiaryContainer"},
                {tag: "primary", container: "primary", content: "onPrimary"},
                {tag: "secondary", container: "secondary", content: "onSecondary"},
                {tag: "tertiary", container: "tertiary", content: "onTertiary"}
            ];
        }

        function test_colorStyles(data) {
            const fab = make({variant: data.tag});
            compare(fab.containerColor, Theme.colors[data.container]);
            compare(fab.contentColor, Theme.colors[data.content]);
            compare(fab.stateLayerColor, fab.contentColor);
            compare(fab.rippleColor, fab.contentColor);
            Theme.setDark(true);
            compare(fab.containerColor, Theme.colors[data.container]);
            compare(fab.contentColor, Theme.colors[data.content]);
            fab.containerColor = "#123456";
            fab.contentColor = "#abcdef";
            tryCompare(fab, "containerColor", "#123456");
            tryCompare(fab, "contentColor", "#abcdef");
        }

        function test_pointerKeyboardAndElevation() {
            const fab = make({});
            let clicks = 0;
            fab.clicked.connect(() => ++clicks);
            mouseMove(scene, fab.x + fab.width / 2, fab.y + fab.height / 2);
            tryCompare(fab, "hovered", true);
            tryCompare(fab, "fabElevation", 8);
            mousePress(fab);
            tryCompare(fab, "down", true);
            tryCompare(fab, "fabElevation", 6);
            verify(findChild(fab, "fabSurfaceRipple").active);
            mouseRelease(fab);
            compare(clicks, 1);
            tryCompare(findChild(fab, "fabSurfaceRipple"), "active", false, 900);
            mouseMove(scene, scene.width - 2, scene.height - 2);
            tryCompare(fab, "hovered", false);
            fab.focus = false;
            fab.forceActiveFocus(Qt.TabFocusReason);
            tryVerify(() => fab.activeFocus);
            verify(fab.visualFocus);
            compare(fab.fabElevation, 6);
            mouseMove(fab, 20, 20);
            verify(fab.hovered && fab.visualFocus);
            tryCompare(findChild(fab, "fabShadow"), "elevation", 6);
            keyClick(Qt.Key_Space);
            compare(clicks, 2);
            keyClick(Qt.Key_Return);
            compare(clicks, 3);
            keyClick(Qt.Key_Enter);
            compare(clicks, 4);
            verify(!fab.checked);
        }

        function test_tooltipAndInvalidConfiguration() {
            const fab = make({});
            mouseMove(scene, fab.x + fab.width / 2, fab.y + fab.height / 2);
            tryCompare(fab, "hovered", true);
            const tip = findChild(fab, "fabTooltip");
            tryCompare(tip, "visible", true, 1200);
            compare(tip.text, fab.Accessible.name);
            compare(tip.y, fab.height + 4);
            mouseMove(scene, scene.width - 2, scene.height - 2);
            tryCompare(fab, "hovered", false);
            keyClick(Qt.Key_Escape);
            verify(!tip.visible);
            fab.forceActiveFocus(Qt.TabFocusReason);
            verify(fab.visualFocus);
            tryCompare(tip, "visible", true, 1200);
            compare(tip.y, fab.height + Appearance.fab.focusOffset + Appearance.fab.focusThickness + 4);
            fab.text = "";
            verify(!tip.visible);
            verify(!fab.valid && !fab.visible && !fab.enabled);
            fab.text = "Create document";
            verify(fab.valid && fab.visible && fab.enabled);
            fab.iconName = "";
            verify(!fab.valid && !fab.visible && !fab.enabled);
            fab.iconName = "add";
            fab.size = "small";
            verify(!fab.valid && !fab.visible && !fab.enabled);
            fab.size = "medium";
            fab.variant = "surface";
            verify(!fab.valid && !fab.visible && !fab.enabled);
            fab.variant = "tertiary";
            verify(fab.valid && fab.visible && fab.enabled);
            fab.enabled = false;
            compare(fab.fabElevation, 0);
            verify(!findChild(fab, "fabSurfaceRipple").enabled);
        }
    }
}
