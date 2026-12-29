import QtQuick
import QtTest
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    width: 1160; height: 860
    Gallery { id: gallery; width: parent.width; height: parent.height; currentId: "RadioButton" }
    TestCase {
        name: "GalleryRadioButton"
        when: windowShown
        function get(name) {
            const item = findChild(gallery, name);
            verify(!!item, name);
            return item;
        }
        function test_preview() {
            const a = get("radioOption-0"), b = get("radioOption-1"), c = get("radioOption-2");
            tryVerify(() => a instanceof M.RadioButton && a.visible && a.selected);
            mouseClick(get("radioLabel-1")); verify(!a.selected && b.selected);
            mouseClick(c); verify(!b.selected && c.selected);
            get("radio-clear").click(); verify(!a.selected && !b.selected && !c.selected);
            get("radio-disableSecond").click();
            mouseClick(get("radioLabel-1")); verify(!b.enabled && !b.selected);
            mouseClick(a); keyClick(Qt.Key_Down); verify(c.selected);
            verify(c.activeFocus && !a.selected && !b.selected);
            tryCompare(findChild(c, "radioDot"), "width", 12);
            const first = get("radioIndicator-0"), last = get("radioIndicator-2");
            const row = get("radioRow-2");
            verify(first instanceof M.RadioButton && first.selected && first.onClick === null);
            mousePress(row, row.width - 5, 24);
            verify(last.interactionSource.pressed);
            mouseRelease(row, row.width - 5, 24);
            verify(!last.interactionSource.pressed && last.selected && !first.selected);
            mouseClick(first); verify(first.selected && !last.selected);
            keyClick(Qt.Key_Down); verify(row.activeFocus && last.selected);
            keyClick(Qt.Key_Down); verify(first.selected && !last.selected);
            get("radio-enabled").click();
            mouseClick(last); verify(!row.enabled && !a.enabled && first.selected);
            get("radio-enabled").click();
            gallery.width = 900;
            get("radio-rtl").click();
            tryVerify(() => row.mirrored && first.x > row.width / 2 && a.x > 0);
            const label = get("radioLabel-0");
            verify(label.x + label.width <= 0 && a.x + label.x >= 0);
            mouseClick(label); verify(a.selected);
            compare(get("radioResult").text, "当前排序：相关度");
            keyClick(Qt.Key_Left);
            verify(c.selected && c.activeFocus);
        }
    }
}
