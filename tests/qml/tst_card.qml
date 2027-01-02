import QtQuick
import QtTest
import "../support"
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Rectangle {
    id: scene
    width: 520; height: 360
    color: Theme.colors.surface

    M.Button { id: before; onClick: () => {}; Text { text: "Before" } }

    Component {
        id: nonInteractiveCard
        M.Card {
            x: 60; y: 60
            Item {
                implicitWidth: 180
                implicitHeight: 92
                M.ToggleButton {
                    objectName: "childBtn"
                    property bool val: false
                    checked: val
                    onCheckedChange: v => val = v
                    Text { text: "Save" }
                }
            }
        }
    }
    Component {
        id: interactiveCard
        M.Card {
            id: c
            x: 60; y: 60
            Accessible.name: "Travel"
            property int clicks: 0
            onClick: () => ++c.clicks
            Item {
                implicitWidth: 180
                implicitHeight: 92
                Text { objectName: "cardText"; text: "Trip details" }
            }
        }
    }
    Component {
        id: elevatedCard
        M.ElevatedCard {
            x: 60; y: 60
            onClick: () => {}
            Item { implicitWidth: 160; implicitHeight: 80 }
        }
    }
    Component {
        id: outlinedCard
        M.OutlinedCard {
            x: 60; y: 60
            onClick: () => {}
            Item { implicitWidth: 160; implicitHeight: 80 }
        }
    }

    WindowCapture { id: capture }

    TestCase {
        name: "Card"
        when: windowShown

        function cleanup() {
            mouseMove(scene, scene.width - 2, scene.height - 2);
            Theme.reset();
        }

        Component {
            id: liveSpec
            QtObject {
                property real radius: 7
                property real width: 3
                property color color: "red"
            }
        }

        function test_destroyedSpecifications() {
            const c = createTemporaryObject(interactiveCard, scene);
            const surface = findChild(c, "cardSurface");
            const spec = liveSpec.createObject(scene);
            c.shape = spec;
            c.border = spec;
            compare(surface.topLeftRadius, 7);
            compare(surface.border.width, 3);
            spec.destroy();
            tryCompare(surface.border, "width", 0);
            compare(surface.topLeftRadius, 0);
            ++c.width;
            compare(c.shape, null);
            compare(c.border, null);
        }

        Component {
            id: constrainedCard
            M.Card {
                height: 200
                ListView {
                    objectName: "list"
                    implicitWidth: 120; implicitHeight: 50
                    Layout.fillHeight: true
                    Layout.minimumHeight: 40
                    Layout.maximumHeight: 60
                }
                Item { objectName: "other"; implicitHeight: 50; Layout.fillHeight: true }
            }
        }

        function test_constrainedFill() {
            const c = createTemporaryObject(constrainedCard, scene);
            const list = findChild(c, "list"), other = findChild(c, "other");
            compare(c.implicitWidth, 120);
            compare(list.height, 60);
            compare(other.height, 140);
            c.height = 60;
            compare(list.height, 40);
            compare(other.height, 20);
        }

        function test_nonInteractiveContainer() {
            const c = createTemporaryObject(nonInteractiveCard, scene);
            verify(!c._interactive);
            compare(c.width, 180);
            compare(c.height, 92);
            compare(findChild(c, "cardSurface").topLeftRadius, 12);
            const child = findChild(c, "childBtn");
            mouseClick(child);
            verify(child.checked);
        }

        function test_interactiveActionAndKeyboard() {
            const c = createTemporaryObject(interactiveCard, scene);
            verify(c._interactive);
            before.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Tab);
            tryVerify(() => c.activeFocus);
            keyClick(Qt.Key_Return);
            compare(c.clicks, 1);
            mouseClick(c, 40, 40);
            compare(c.clicks, 2);
        }

        function test_cornerRepaint_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_cornerRepaint(data) {
            Theme.setThemeMode(data.tag);
            mouseMove(scene, 500, 340);
            const card = createTemporaryObject(interactiveCard, scene, { shape: 0 });
            const surface = findChild(card, "cardSurface");
            function corner(x) {
                return capture.pixel(grabImage(capture), card, x, card.height - 2);
            }
            compare(corner(1), surface.color);
            card.shape = { bottomStart: 18, bottomEnd: 0 };
            compare(corner(1), scene.color);
            compare(corner(card.width - 2), surface.color);
            card.shape = 0;
            compare(corner(1), surface.color);
        }

        function test_focusRingPlacement_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_focusRingPlacement(data) {
            Theme.setThemeMode(data.tag);
            const c = createTemporaryObject(interactiveCard, scene, {
                shape: { topStart: 0, topEnd: 1, bottomStart: 12, bottomEnd: 28 }
            });
            const ring = findChild(c, "cardFocusRing"), input = findChild(c, "cardInput");
            c.forceActiveFocus(Qt.TabFocusReason);
            tryVerify(() => ring.visible);
            for (const clipped of [false, true, false]) {
                c.clip = clipped;
                const margin = clipped ? Appearance.card.focusOffset
                                       : -(Appearance.card.focusOffset + Appearance.card.focusThickness);
                compare(ring.x, margin);
                compare(ring.y, margin);
                compare(ring.topLeftRadius, Math.max(0, -margin));
                compare(ring.topRightRadius, Math.max(0, 1 - margin));
                compare(ring.bottomLeftRadius, 12 - margin);
                compare(ring.bottomRightRadius, 28 - margin);
                compare(input.width, 180);
                compare(input.height, 92);
                // Sample the composed scene: grabbing the ring alone misses clipping.
                const image = grabImage(capture);
                const edge = margin + ring.border.width / 2;
                for (const [x, y] of [[edge, 46], [180 - edge, 46], [90, edge], [90, 92 - edge]]) {
                    compare(capture.pixel(image, c, x, y, Math.floor), Theme.colors.secondary);
                }
            }
            c.clip = true;
            mouseClick(c, 1, 46);
            compare(c.clicks, 1);
            verify(!ring.visible);
        }

        function test_variantsColorsAndElevation_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_variantsColorsAndElevation(data) {
            Theme.setThemeMode(data.tag);
            const filled = createTemporaryObject(interactiveCard, scene);
            compare(filled.colors.containerColor, Theme.colors.surfaceContainerHighest);
            compare(filled.colors.contentColor, Theme.colors.onSurface);
            compare(filled._targetElevation, 0);
            mouseMove(filled, 30, 30);
            tryCompare(filled, "_targetElevation", 1);
            filled.destroy();

            mouseMove(scene, scene.width - 2, scene.height - 2);
            const elev = createTemporaryObject(elevatedCard, scene);
            compare(elev.colors.containerColor, Theme.colors.surfaceContainerLow);
            compare(elev._targetElevation, 1);
            mouseMove(elev, 30, 30);
            tryCompare(elev, "_targetElevation", 3);
            elev.destroy();

            mouseMove(scene, scene.width - 2, scene.height - 2);
            const outl = createTemporaryObject(outlinedCard, scene);
            compare(outl.colors.containerColor, Theme.colors.surface);
            compare(findChild(outl, "cardSurface").border.width, 1);
            compare(findChild(outl, "cardSurface").border.color, Theme.colors.outlineVariant);
        }
    }
}
