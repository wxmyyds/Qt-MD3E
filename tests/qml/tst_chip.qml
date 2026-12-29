import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Rectangle {
    id: scene
    width: 540; height: 260
    color: Theme.colors.surface

    Component {
        id: filterFactory
        M.FilterChip {
            id: fc
            interactionSource: QtObject {
                property bool hovered: false
                property bool focused: false
                property bool pressed: false
                property bool dragged: false
            }
            x: 24; y: 24
            property bool sel: false
            property int clicks: 0
            selected: sel
            onClick: () => { ++fc.clicks; fc.sel = !fc.sel; }
            leadingIcon: fc.sel ? checkComp : null
            Component { id: checkComp; MaterialSymbol { objectName: "leadIcon"; text: "check"; iconSize: M.FilterChipDefaults.iconSize } }
            label: Text { objectName: "chipLabel"; text: "Filter" }
        }
    }
    Component {
        id: elevFilterFactory
        M.ElevatedFilterChip {
            x: 24; y: 84
            selected: false
            onClick: () => {}
            label: Text { text: "Elevated" }
        }
    }
    Component {
        id: inputFactory
        M.InputChip {
            id: ic
            x: 24; y: 144
            property bool sel: false
            property int dismisses: 0
            selected: sel
            onClick: () => ic.sel = !ic.sel
            avatar: Rectangle { width: M.InputChipDefaults.avatarSize; height: width; radius: width / 2; color: Theme.colors.primary }
            label: Text { text: "Person" }
            trailingIcon: MouseArea {
                objectName: "dismissBtn"
                implicitWidth: M.InputChipDefaults.iconSize
                implicitHeight: M.InputChipDefaults.iconSize
                onClicked: ++ic.dismisses
                MaterialSymbol { anchors.centerIn: parent; text: "close"; iconSize: M.InputChipDefaults.iconSize }
            }
        }
    }

    TestCase {
        name: "Chip"
        when: windowShown

        function test_interactionSourceRelease() {
            const chip = createTemporaryObject(filterFactory, scene);
            mouseMove(chip, 24, 24);
            tryCompare(chip.interactionSource, "hovered", true);
            mousePress(chip);
            verify(chip.interactionSource.pressed);
            mouseRelease(chip);
            verify(!chip.interactionSource.pressed);
            mouseMove(scene, scene.width - 2, scene.height - 2);
            tryCompare(chip.interactionSource, "hovered", false);
        }

        function cleanup() {
            mouseMove(scene, scene.width - 2, scene.height - 2);
            Theme.reset();
        }

        function test_filterChipGeometryAndToggle_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_filterChipGeometryAndToggle(data) {
            Theme.setThemeMode(data.tag);
            compare(M.FilterChipDefaults.height, 32);
            compare(M.FilterChipDefaults.iconSize, 18);
            const fc = createTemporaryObject(filterFactory, scene);
            wait(10);
            compare(fc.height, 48);
            verify(!fc.selected);
            const surface = findChild(fc, "chipSurface");
            compare(surface.topLeftRadius, 12);
            compare(fc.colors.leadingIconColor, Theme.colors.onSurfaceVariant);
            compare(fc._startPad, 16);
            mouseClick(fc);
            compare(fc.clicks, 1);
            verify(fc.selected);
            verify(!!findChild(fc, "leadIcon"));
            tryCompare(surface, "topLeftRadius", 16);
            compare(fc._startPad, 8);
            compare(fc._startGap, 4);
            compare(fc._endPad, 16);
            fc.horizontalArrangement = M.FilterChipDefaults.horizontalArrangement(6);
            compare(fc._startGap, 6);
            compare(fc._endPad, 14);
        }

        function test_elevatedAndInputChip() {
            compare(M.InputChipDefaults.height, 32);
            compare(M.InputChipDefaults.avatarSize, 24);
            const ef = createTemporaryObject(elevFilterFactory, scene);
            compare(ef._targetElevation, 1);
            mouseMove(ef, 24, 24);
            tryCompare(ef, "_targetElevation", 3);

            const ic = createTemporaryObject(inputFactory, scene);
            wait(10);
            mouseClick(ic, 20, 24);
            verify(ic.selected);
            compare(ic._startPad, 4);
            compare(ic._endPad, 8);
            compare(ic.colors.leadingIconColor, Theme.colors.onSurfaceVariant);
            const dismiss = findChild(ic, "dismissBtn");
            mouseClick(dismiss);
            compare(ic.dismisses, 1);
        }
    }
}
