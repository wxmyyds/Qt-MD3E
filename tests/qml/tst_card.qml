import QtQuick
import QtTest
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

    TestCase {
        name: "Card"
        when: windowShown

        function cleanup() {
            mouseMove(scene, scene.width - 2, scene.height - 2);
            Theme.reset();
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
