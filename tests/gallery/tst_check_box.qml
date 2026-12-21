import QtQuick
import QtTest
import QtMD3E.Gallery

Item {
    width: 1160
    height: 810
    Gallery { id: gallery; width: parent.width; height: parent.height; currentId: "CheckBox" }
    TestCase {
        name: "GalleryCheckBox"
        when: windowShown
        function control(name) {
            const item = findChild(gallery, name);
            verify(item !== null, name);
            return item;
        }
        function test_preview() {
            verify(gallery.pages.some(page => page.id === "CheckBox"));
            const box = control("currentCheckBox");
            tryVerify(() => box.visible && box.width > 48);
            control("checkBox-state-1").click();
            compare(box.checkState, Qt.PartiallyChecked);
            mouseClick(box, box.width - 5, 24);
            compare(box.checkState, Qt.Checked);
            compare(control("checkBox-state-2").variant, "tonal");
            control("checkBox-error").click();
            control("checkBox-showLabel").click();
            verify(box.error && box.valid && box.Accessible.description.length > 0);
            compare(box.width, 48);
            control("checkBox-enabled").click();
            mouseClick(box);
            verify(!box.enabled && box.checked);
            control("checkBox-enabled").click();
            control("checkBox-showLabel").click();
            control("checkBox-rtl").click();
            gallery.width = 900;
            tryVerify(() => box.mirrored && box.indicator.x > 0);
            const all = control("checkBoxAll");
            const children = [0, 1, 2].map(i => control("checkBoxChild-" + i));
            verify(all.mirrored && children.every(item => item.mirrored));
            compare(all.contentItem.effectiveHorizontalAlignment, Text.AlignRight);
            verify(children.every(item => item.contentItem.effectiveHorizontalAlignment === Text.AlignRight));
            tryVerify(() => children.every(item => all.x + all.width - item.x - item.width === 32));
            compare(all.checkState, Qt.PartiallyChecked);
            mouseClick(all);
            verify(children.every(item => item.checked));
            mouseClick(children[0]);
            compare(all.checkState, Qt.PartiallyChecked);
            all.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Return);
            verify(all.checked && children.every(item => item.checked));
            keyClick(Qt.Key_Space);
            verify(children.every(item => !item.checked));
            compare(all.checkState, Qt.Unchecked);
            keyPress(Qt.Key_Space);
            gallery.currentId = "Card";
            keyRelease(Qt.Key_Space);
            verify(!all.activeFocus && !all.checked);
        }
    }
}
