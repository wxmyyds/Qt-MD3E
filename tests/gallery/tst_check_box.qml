import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    width: 1160
    height: 810
    Gallery { id: gallery; width: parent.width; height: parent.height; currentId: "Checkbox" }
    TestCase {
        name: "GalleryCheckbox"
        when: windowShown
        function control(name) {
            const item = findChild(gallery, name);
            verify(item !== null, name);
            return item;
        }
        function test_preview() {
            verify(gallery.pages.some(page => page.id === "Checkbox"));
            const box = control("currentCheckbox");
            const label = control("currentCheckboxLabel");
            verify(box instanceof M.TriStateCheckbox && label.visible);
            compare(box.width, 48);
            control("checkBox-state-1").click();
            compare(box.state, M.ToggleableState.Indeterminate);
            verify(findChild(box, "checkboxInput").Accessible.checkStateMixed);
            mouseClick(label);
            compare(box.state, M.ToggleableState.On);
            verify(control("checkBox-state-2").checked);
            control("checkBox-error").click();
            control("checkBox-showLabel").click();
            verify(!label.visible && box.Accessible.description.length > 0);
            compare(box.colors.checkedBoxColor, Theme.colors.error);
            control("checkBox-enabled").click();
            mouseClick(box);
            verify(!box.enabled && box.state === M.ToggleableState.On);
            control("checkBox-enabled").click();
            control("checkBox-showLabel").click();
            control("checkBox-rtl").click();
            gallery.width = 900;
            tryVerify(() => label.x + label.width <= box.x);
            const all = control("checkBoxAll");
            const children = [0, 1, 2].map(i => control("checkBoxChild-" + i));
            verify(all instanceof M.TriStateCheckbox);
            verify(children.every(item => item instanceof M.Checkbox));
            compare(control("checkBoxAllLabel").effectiveHorizontalAlignment, Text.AlignRight);
            tryVerify(() => children.every(item => all.mapToItem(gallery, 0, 0).x - item.mapToItem(gallery, 0, 0).x === 32));
            compare(all.state, M.ToggleableState.Indeterminate);
            mouseClick(all);
            verify(children.every(item => item.checked));
            mouseClick(control("checkBoxLabel-0"));
            verify(!children[0].checked);
            compare(all.state, M.ToggleableState.Indeterminate);
            all.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Return);
            verify(all.state === M.ToggleableState.On && children.every(item => item.checked));
            keyClick(Qt.Key_Space);
            verify(children.every(item => !item.checked));
            compare(all.state, M.ToggleableState.Off);
            keyPress(Qt.Key_Space);
            gallery.currentId = "Card";
            keyRelease(Qt.Key_Space);
            verify(!all.activeFocus && all.state === M.ToggleableState.Off);
        }
    }
}
