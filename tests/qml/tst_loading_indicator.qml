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

        function pixel(image, item, x, y) {
            const point = item.mapToItem(scene, x, y);
            const scale = scene.Screen.devicePixelRatio;
            return image.pixel(Math.floor(point.x * scale), Math.floor(point.y * scale));
        }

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

        function test_sharedShapes_data() { return test_theme_data(); }
        function test_sharedShapes(data) {
            Theme.setThemeMode(data.tag);
            const plain = createTemporaryObject(plainFactory, scene, { progress: 0 });
            const contained = createTemporaryObject(containedFactory, scene, { x: 96, progress: 1 });
            verify(plain.shapes === contained.shapes);
            for (const sequence of [plain.shapes.determinateMorphs, plain.shapes.indeterminateMorphs]) {
                verify(Object.isFrozen(sequence));
                verify(typeof sequence.interpolate === "function");
                const frame = sequence.interpolate(0, 0.5, 1);
                const x = frame[0];
                frame[0] = x + 1;
                compare(frame[0], x + 1);
                compare(sequence.interpolate(0, 0.5, 1)[0], x);
            }

            const first = findChild(plain, "loadingCanvas"), second = findChild(contained, "loadingCanvas");
            tryVerify(() => !!first.context && !!second.context);
            verify(first.context !== second.context);
            const image = grabImage(scene);
            compare(pixel(image, plain, 24, 24), Theme.colors.primary);
            compare(pixel(image, contained, 24, 24), Theme.colors.onPrimaryContainer);

            plain.progress = NaN;
            contained.progress = NaN;
            plain.advance(800);
            compare(plain._morphIndex, 1);
            compare(contained._elapsedMs, 0);
            contained.advance(160);
            plain.progress = 0.5;
            compare(plain._elapsedMs, 0);
            compare(contained._elapsedMs, 160);
            plain.color = Theme.colors.error;
            tryVerify(() => Qt.colorEqual(pixel(grabImage(scene), plain, 24, 24), Theme.colors.error));
            compare(pixel(grabImage(scene), contained, 24, 24), Theme.colors.onPrimaryContainer);
        }

        function test_pixelsAndNoShadow() {
            Theme.setThemeMode("light");
            const indicator = createTemporaryObject(containedFactory, scene, { y: 8, width: 96, height: 96, progress: 1.0 });
            wait(40);
            const shot = grabImage(scene);
            compare(pixel(shot, indicator, 48, 48), Theme.colors.onPrimaryContainer);
            compare(pixel(shot, indicator, 48, 3), Theme.colors.primaryContainer);
            compare(pixel(shot, indicator, -2, 48), Theme.colors.surface);
            compare(pixel(shot, indicator, 48, 98), Theme.colors.surface);
        }
    }
}
