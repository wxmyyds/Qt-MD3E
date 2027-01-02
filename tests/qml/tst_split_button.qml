import QtQuick
import QtTest
import "../support"
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Rectangle {
    id: scene
    width: 560; height: 320
    color: Theme.colors.surface

    Component {
        id: splitFactory
        Item {
            id: wrap
            x: 60; y: 60
            property real sizeHeight: M.SplitButtonDefaults.smallContainerHeight
            property bool menuOpen: false
            property int leadClicks: 0
            property int itemClicks: 0
            implicitWidth: layout.implicitWidth
            implicitHeight: layout.implicitHeight

            M.SplitButtonLayout {
                id: layout
                objectName: "splitLayout"
                leadingButton: M.SplitButtonLeadingButton {
                    objectName: "leadBtn"
                    minContainerHeight: wrap.sizeHeight
                    onClick: () => ++wrap.leadClicks
                    MaterialSymbol { text: "send" }
                    Text { text: "Send" }
                }
                trailingButton: M.SplitButtonTrailingButton {
                    objectName: "trailBtn"
                    minContainerHeight: wrap.sizeHeight
                    Accessible.name: "More options"
                    checked: wrap.menuOpen
                    onCheckedChange: v => wrap.menuOpen = v
                    MaterialSymbol {
                        objectName: "arrowIcon"
                        text: "keyboard_arrow_down"
                        rotation: wrap.menuOpen ? 180 : 0
                    }
                }
            }

            M.DropdownMenuPopup {
                expanded: wrap.menuOpen
                onDismissRequest: () => wrap.menuOpen = false
                M.DropdownMenuGroup {
                    shapes: M.MenuDefaults.groupShape(0, 1)
                    M.DropdownMenuItem {
                        objectName: "menuItem0"
                        text: Text { text: "Schedule send" }
                        shape: M.MenuDefaults.itemShape(0, 1).shape
                        onClick: () => { ++wrap.itemClicks; wrap.menuOpen = false; }
                    }
                }
            }
        }
    }

    Component {
        id: trailingFactory
        M.SplitButtonTrailingButton {
            x: 60; y: 60
            Accessible.name: "More options"
            onCheckedChange: next => checked = next
        }
    }

    WindowCapture { id: capture }

    TestCase {
        name: "SplitButton"
        when: windowShown

        function cleanup() { Theme.reset(); }

        function test_reassignDefaultSplitShapes() {
            const item = createTemporaryObject(trailingFactory, scene);
            const saved = item.shapes;
            item.minContainerHeight = 96;
            verify(item.shapes !== saved);
            item.shapes = saved;
            wait(1);
            verify(!!item.shapes && item.shapes === saved);
        }

        function test_sizes_data() {
            return [
                { tag: "extraSmall", h: 32, trailW: 48, inner: 4 },
                { tag: "small", h: 40, trailW: 48, inner: 4 },
                { tag: "medium", h: 56, trailW: 56, inner: 4 },
                { tag: "large", h: 96, trailW: 96, inner: 8 },
                { tag: "extraLarge", h: 136, trailW: 136, inner: 12 }
            ];
        }

        function test_sizes(data) {
            const w = createTemporaryObject(splitFactory, scene, { sizeHeight: data.h });
            wait(10);
            const layout = findChild(w, "splitLayout");
            const lead = findChild(w, "leadBtn");
            const trail = findChild(w, "trailBtn");
            compare(layout.implicitHeight, Math.max(48, data.h));
            compare(trail.width, data.trailW);
            compare(trail.parent.x - lead.parent.width, M.SplitButtonDefaults.spacing);
        }

        function test_checkedOverlay_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_checkedOverlay(data) {
            Theme.setThemeMode(data.tag);
            mouseMove(scene, scene.width - 2, scene.height - 2);
            const trail = createTemporaryObject(trailingFactory, scene);
            const bg = trail.background;
            function center() {
                return capture.pixel(grabImage(capture), bg, bg.width / 2, bg.height / 2);
            }
            function selected() {
                const pixel = center();
                const ink = trail.colors.contentColor;
                const base = trail.colors.containerColor;
                return ["r", "g", "b"].every(c => Math.abs(pixel[c] - (0.9 * base[c] + 0.1 * ink[c])) <= 2 / 255);
            }
            tryVerify(() => Qt.colorEqual(center(), trail.colors.containerColor));
            trail.checked = true;
            tryVerify(selected);
            trail.enabled = false;
            tryCompare(bg, "color", trail.colors.disabledContainerColor);
            const disabled = center();
            trail.checked = false;
            compare(center(), disabled);
            trail.checked = true;
            trail.enabled = true;
            tryVerify(selected);
            trail.onCheckedChange = null;
            tryVerify(() => Qt.colorEqual(center(), trail.colors.containerColor));
        }

        function test_interactionAndPopup() {
            const w = createTemporaryObject(splitFactory, scene);
            wait(10);
            const lead = findChild(w, "leadBtn");
            const trail = findChild(w, "trailBtn");
            mouseClick(lead);
            compare(w.leadClicks, 1);
            verify(!w.menuOpen);

            mouseClick(trail);
            verify(w.menuOpen && trail.checked);
            const item0 = findChild(scene.Window.window.contentItem, "menuItem0");
            verify(!!item0);
            mouseClick(item0);
            compare(w.itemClicks, 1);
            verify(!w.menuOpen && !trail.checked);
        }
    }
}
