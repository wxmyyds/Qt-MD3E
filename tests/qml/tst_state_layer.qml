pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme

Rectangle {
    id: scene
    width: 180; height: 100
    color: Theme.colors.surface

    Item {
        id: captureArea
        width: scene.width * scene.Screen.devicePixelRatio
        height: scene.height * scene.Screen.devicePixelRatio
    }
    Item {
        id: host
        x: 16; y: 12; width: 120; height: 64
    }
    Component { id: factory; M.StateLayer { anchors.fill: parent } }

    TestCase {
        name: "StateLayerRendering"
        when: windowShown

        function pixel(item, x, y) {
            const p = item.mapToItem(scene, x, y);
            const image = grabImage(captureArea);
            // The software backend crops in pixels. On fractional Wayland
            // displays the window's actual DPR may differ from the screen's.
            const scale = scene.GraphicsInfo.api === GraphicsInfo.Software
                ? scene.Screen.devicePixelRatio : image.width / captureArea.width;
            return image.pixel(Math.round(p.x * scale), Math.round(p.y * scale));
        }

        function cleanup() {
            host.enabled = true;
            host.width = 120;
            Theme.reset();
        }

        function test_render_data() {
            return [{ tag: "light", dark: false }, { tag: "dark", dark: true }];
        }

        function test_render(data) {
            Theme.setDark(data.dark);
            const layer = createTemporaryObject(factory, host, { layerRadius: 32, hoverOpacity: 1 });
            verify(layer.Accessible.ignored && !layer.activeFocusOnTab);
            const ink = layer.children[0];
            tryVerify(() => Qt.colorEqual(pixel(layer, 60, 32), scene.color));
            layer.hovered = true;
            tryVerify(() => ink.opacity === 1 && Qt.colorEqual(pixel(layer, 60, 32), Theme.colors.onSurface));
            compare(pixel(layer, 1, 1), scene.color);
            layer.leftRadius = 0;
            layer.bottomLeftRadius = 32;
            compare(layer.topLeftRadius, 0);
            compare(layer.bottomLeftRadius, 32);
            tryVerify(() => Qt.colorEqual(pixel(layer, 1, 1), layer.color));
            compare(pixel(layer, 1, 62), scene.color);
            compare(pixel(layer, 118, 1), scene.color);
            host.width = 148;
            layer.rightRadius = 0;
            tryVerify(() => Qt.colorEqual(pixel(layer, 145, 1), layer.color));
            const old = layer.color.toString();
            Theme.setDark(!data.dark);
            verify(!Qt.colorEqual(old, layer.color));
            tryVerify(() => Qt.colorEqual(pixel(layer, 60, 32), Theme.colors.onSurface));
            layer.hoverColor = layer.color;
            layer.color = "#953040";
            compare(layer.activeColor, Theme.colors.onSurface);
            layer.hoverColor = "#409530";
            tryVerify(() => Qt.colorEqual(pixel(layer, 60, 32), "#409530"));
            layer.hoverOpacity = 0.5;
            tryVerify(() => ink.opacity === 0.5);
            const fill = pixel(layer, 60, 32);
            verify(!Qt.colorEqual(fill, layer.activeColor) && !Qt.colorEqual(fill, scene.color));
            host.enabled = false;
            compare(ink.opacity, 0);
            tryVerify(() => Qt.colorEqual(pixel(layer, 60, 32), scene.color));
            host.enabled = true;
            tryVerify(() => ink.opacity === 0.5 && Qt.colorEqual(pixel(layer, 60, 32), fill));
        }

        function test_interruption() {
            const layer = createTemporaryObject(factory, host, { dragged: true, draggedOpacity: 1 });
            const ink = layer.children[0];
            tryVerify(() => ink.opacity === 1 && Qt.colorEqual(pixel(layer, 60, 32), layer.color));
            layer.dragged = false;
            compare(layer.activeOpacity, 0);
            tryVerify(() => ink.opacity > 0 && ink.opacity < 1);
            const mid = pixel(layer, 60, 32);
            verify(!Qt.colorEqual(mid, scene.color) && !Qt.colorEqual(mid, layer.color));
            layer.hovered = true;
            layer.pressed = true;
            layer.dragged = true;
            tryVerify(() => ink.opacity === 1 && Qt.colorEqual(pixel(layer, 60, 32), layer.color));
            layer.dragged = false;
            layer.pressed = false;
            layer.hovered = false;
            host.enabled = false;
            compare(ink.opacity, 0);
            tryVerify(() => Qt.colorEqual(pixel(layer, 60, 32), scene.color));
        }
    }
}
