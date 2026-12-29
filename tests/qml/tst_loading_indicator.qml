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
        id: plainFactory
        M.LoadingIndicator {
            x: 32; y: 32
            Accessible.name: "正在加载文章"
        }
    }

    Component {
        id: containedFactory
        M.ContainedLoadingIndicator {
            x: 32; y: 32
            Accessible.name: "正在加载文章"
        }
    }

    TestCase {
        name: "LoadingIndicator"
        when: windowShown

        function cleanup() { Theme.reset(); }

        function test_defaults() {
            compare(M.LoadingIndicatorDefaults.containerWidth, 48);
            compare(M.LoadingIndicatorDefaults.containerHeight, 48);
            compare(M.LoadingIndicatorDefaults.indicatorSize, 38);

            const plain = createTemporaryObject(plainFactory, scene);
            compare(plain.width, 48);
            compare(plain.height, 48);
            verify(!plain.determinate && plain.valid);
            compare(plain.Accessible.role, Accessible.ProgressBar);
            verify(!plain.activeFocusOnTab);
            verify(!findChild(plain, "loadingContainer").visible);

            const contained = createTemporaryObject(containedFactory, scene);
            const bg = findChild(contained, "loadingContainer");
            verify(bg.visible);
            compare(bg.radius, 24);
        }

        function test_theme_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_theme(data) {
            Theme.setThemeMode(data.tag);
            const plain = createTemporaryObject(plainFactory, scene);
            compare(plain.color, Theme.colors.primary);

            const contained = createTemporaryObject(containedFactory, scene);
            compare(contained.indicatorColor, Theme.colors.onPrimaryContainer);
            compare(contained.containerColor, Theme.colors.primaryContainer);
            contained.indicatorColor = Theme.colors.tertiary;
            compare(contained.indicatorColor, Theme.colors.tertiary);

            const before = behind.clicks;
            mouseClick(plain, 24, 24);
            compare(behind.clicks, before + 1);
            verify(!plain.activeFocus);
        }

        function test_indeterminateMorphAndRotation() {
            const indicator = createTemporaryObject(plainFactory, scene);
            compare(indicator._morphIndex, 0);
            compare(indicator._quarterAngle, 90);
            indicator.advance(160);
            verify(indicator._morphProgress > 0.7 && indicator._morphProgress < 1.0);
            verify(indicator._globalAngle > 10 && indicator._globalAngle < 20);
            indicator.advance(200);
            compare(indicator._morphProgress, 1);
            indicator.advance(300);
            compare(indicator._morphIndex, 1);
            compare(indicator._quarterAngle, 180);
            indicator.advance(650 * 6);
            compare(indicator._morphIndex, 0);
        }

        function test_determinateProgress() {
            const indicator = createTemporaryObject(plainFactory, scene, { progress: 0.0 });
            verify(indicator.determinate && indicator.valid);
            compare(indicator.clampedProgress, 0);
            compare(indicator.value, 0);
            indicator.progress = 0.5;
            compare(indicator.clampedProgress, 0.5);
            compare(indicator.value, 50);
            indicator.progress = 1.4;
            compare(indicator.clampedProgress, 1);
            indicator.progress = -0.5;
            compare(indicator.clampedProgress, 0);
            indicator.progress = Infinity;
            verify(!indicator.valid && !indicator.visible);
        }

        function test_pixelsAndNoShadow() {
            Theme.setThemeMode("light");
            const indicator = createTemporaryObject(containedFactory, scene, { width: 96, height: 96, progress: 1.0 });
            wait(40);
            const shot = grabImage(scene);
            compare(shot.pixel(32 + 48, 32 + 48), Theme.colors.onPrimaryContainer);
            compare(shot.pixel(32 + 48, 32 + 3), Theme.colors.primaryContainer);
            compare(shot.pixel(30, 32 + 48), Theme.colors.surface);
            compare(shot.pixel(32 + 48, 32 + 98), Theme.colors.surface);
        }
    }
}
