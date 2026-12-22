import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M

Rectangle {
    id: scene
    width: 320; height: 220
    color: Theme.colors.surface

    MouseArea {
        id: behind
        anchors.fill: parent
        property int clicks: 0
        onClicked: clicks++
    }

    Component {
        id: factory
        M.LoadingIndicator {
            x: 32; y: 32
            Accessible.name: "正在加载文章"
        }
    }

    TestCase {
        name: "LoadingIndicator"
        when: windowShown
        property var indicator

        function init() {
            indicator = createTemporaryObject(factory, scene);
            verify(!!indicator);
        }

        function cleanup() {
            Theme.reset();
        }

        function test_defaults() {
            compare(indicator.width, 48);
            compare(indicator.height, 48);
            compare(Appearance.loadingIndicator.containerSize, 48);
            compare(Appearance.loadingIndicator.indicatorSize, 38);
            compare(Appearance.loadingIndicator.minimumSize, 24);
            compare(Appearance.loadingIndicator.maximumSize, 240);
            compare(indicator.contained, false);
            compare(indicator.running, true);
            verify(!indicator.determinate);
            verify(indicator.valid && indicator.active);
            compare(indicator.Accessible.role, Accessible.ProgressBar);
            compare(indicator.Accessible.ignored, false);
            verify(!indicator.activeFocusOnTab);

            const bg = findChild(indicator, "loadingContainer");
            verify(!bg.visible);
            indicator.contained = true;
            verify(bg.visible);
            compare(bg.radius, 24);
        }

        function test_theme_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_theme(data) {
            Theme.setThemeMode(data.tag);
            compare(indicator.indicatorColor, Theme.colors.primary);
            compare(indicator.containerColor, Theme.colors.primaryContainer);
            indicator.contained = true;
            compare(indicator.indicatorColor, Theme.colors.onPrimaryContainer);
            indicator.indicatorColor = Theme.colors.tertiary;
            compare(indicator.indicatorColor, Theme.colors.tertiary);

            // Non-interactive: pointer events pass through to underlying controls.
            const before = behind.clicks;
            mouseClick(indicator, 24, 24);
            compare(behind.clicks, before + 1);
            verify(!indicator.activeFocus);
        }

        function test_indeterminateMorphAndRotation() {
            compare(indicator._morphIndex, 0);
            compare(indicator._quarterAngle, 90);
            indicator.advance(160);
            verify(indicator._morphProgress > 0.7 && indicator._morphProgress < 1.0);
            verify(indicator._globalAngle > 10 && indicator._globalAngle < 20);
            indicator.advance(200);
            compare(indicator._morphProgress, 1);
            indicator.advance(300); // total 660ms -> crosses 650ms MorphInterval
            compare(indicator._morphIndex, 1);
            compare(indicator._quarterAngle, 180);
            indicator.advance(650 * 6);
            compare(indicator._morphIndex, 0); // 7-shape cycle wraps back to 0

            indicator.running = false;
            verify(!indicator.active);
            compare(indicator.Accessible.ignored, true);
            compare(indicator._morphIndex, 0);
        }

        function test_determinateProgress() {
            indicator.running = false;
            indicator.progress = 0.0;
            verify(indicator.determinate && indicator.active);
            compare(indicator.clampedProgress, 0);
            compare(indicator.value, 0);
            compare(indicator.minimumValue, 0);
            compare(indicator.maximumValue, 100);

            indicator.progress = 0.5;
            compare(indicator.clampedProgress, 0.5);
            compare(indicator.value, 50);

            indicator.progress = 1.4;
            compare(indicator.clampedProgress, 1);
            compare(indicator.value, 100);

            indicator.progress = -0.5;
            compare(indicator.clampedProgress, 0);
            compare(indicator.value, 0);

            indicator.progress = NaN;
            verify(!indicator.determinate && !indicator.active);
        }

        function test_showDelay() {
            const delayed = createTemporaryObject(factory, scene, { showDelay: 120 });
            verify(delayed.valid && !delayed.active);
            compare(delayed.Accessible.ignored, true);
            wait(50);
            verify(!delayed.active);
            tryVerify(() => delayed.active, 400);
            compare(delayed.Accessible.ignored, false);

            delayed.running = false;
            verify(!delayed.active);
            delayed.running = true;
            verify(!delayed.active);
            delayed.running = false;
            wait(150);
            verify(!delayed.active);
        }

        function test_sizingAndBounds() {
            indicator.width = 160;
            indicator.height = 96;
            const vp = findChild(indicator, "loadingViewport");
            compare(vp.width, 96);
            compare(vp.height, 96);
            compare(vp.x, 32);
            compare(vp.y, 0);

            indicator.showDelay = -5;
            verify(!indicator.valid && !indicator.visible && !indicator.active);
            indicator.showDelay = 0;
            verify(indicator.valid && indicator.visible);

            indicator.progress = Infinity;
            verify(!indicator.valid && !indicator.visible && !indicator.active);
        }

        function test_pixelsAndNoShadow() {
            Theme.setThemeMode("light");
            indicator.width = 96;
            indicator.height = 96;
            indicator.contained = true;
            indicator.progress = 1.0;
            wait(40);
            const shot = grabImage(scene);
            // Center pixel must match onPrimaryContainer (active SoftBurst shape).
            compare(shot.pixel(32 + 48, 32 + 48), Theme.colors.onPrimaryContainer);
            // Outer ring inside 96x96 circle (e.g. +46, 0 -> radius 46 > 38/48*48=38) must be primaryContainer.
            compare(shot.pixel(32 + 48, 32 + 3), Theme.colors.primaryContainer);
            // Pixels just outside the 96x96 bounds must equal surface (no elevation shadow).
            compare(shot.pixel(30, 32 + 48), Theme.colors.surface);
            compare(shot.pixel(32 + 48, 32 + 98), Theme.colors.surface);
        }
    }
}
