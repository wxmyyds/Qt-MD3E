import QtQuick
import QtTest
import MD3E.Theme

Item {
    id: root
    width: 320
    height: 180
    required property var scenes

    // The overlay belongs to the window, not to the loaded component.
    Window {
        id: stage
        visible: true
        color: Theme.colors.surface
        width: scene.width || 320
        height: scene.height || 180
        Rectangle {
            anchors.fill: parent
            color: Theme.colors.surface
        }
        Loader { id: scene }
    }

    Row {
        id: pair
        Image { id: light }
        Image { id: dark }
    }

    TestCase {
        name: "ComponentScreenshots"
        when: windowShown

        function initTestCase() {
            verify(Theme.setColorEngineName("mcu"), "Build with MD3E_WITH_MCU=ON");
            Theme.setSeedColor("#669cb1");
            Theme.setColorSpec(2025);
            compare(Theme.effectiveColorSpec, 2025);
        }

        function test_capture_data() {
            return root.scenes.map(name => ({ tag: name }));
        }

        function capture(target, url) {
            Theme.setDark(target === dark);
            scene.source = url;
            tryCompare(scene, "status", Loader.Ready);
            verify(scene.width > 0 && scene.height > 0);
            tryCompare(stage.contentItem, "width", scene.width);
            tryCompare(stage.contentItem, "height", scene.height);
            wait(40);
            if (scene.item.prepare)
                scene.item.prepare();
            wait(scene.item.settleMs ?? 600);
            verify(stage.contentItem.grabToImage(result => target.source = result.url));
            tryCompare(target, "status", Image.Ready);
            compare(target.width, scene.width);
            compare(target.height, scene.height);
            scene.source = "";
            wait(0);
        }

        function test_capture(data) {
            const url = Qt.resolvedUrl("scenes/" + data.tag + ".qml");
            capture(light, url);
            capture(dark, url);
            compare(light.width, dark.width);
            compare(light.height, dark.height);
            tryCompare(pair, "width", 2 * light.width);
            let saved = false;
            verify(pair.grabToImage(result => saved = result.saveToFile(data.tag + ".png")));
            tryVerify(() => saved);
        }

        function cleanup() {
            light.source = "";
            dark.source = "";
            scene.source = "";
        }
    }
}
