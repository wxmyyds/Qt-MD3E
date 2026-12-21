import QtQuick
import QtTest
import QtMD3E.Gallery

Item {
    width: 1160
    height: 810
    Gallery { id: gallery; width: parent.width; height: parent.height; currentId: "Chip" }
    TestCase {
        name: "GalleryChip"
        when: windowShown
        function control(name) {
            const item = findChild(gallery, name);
            verify(!!item, name);
            return item;
        }
        function test_preview() {
            verify(gallery.pages.some(page => page.id === "Chip"));
            const chip = control("currentChip"), menu = control("chipMenu");
            tryVerify(() => chip.visible && chip.valid && chip.width >= 96);
            mouseClick(chip, 20, 24);
            verify(control("chip-checked").checked);
            mouseClick(findChild(chip, "chipAction"));
            tryVerify(() => menu.opened);
            const win = gallery.Window.window.contentItem;
            tryVerify(() => !!findChild(win, "menuItem-1"));
            mouseClick(findChild(win, "menuItem-1"));
            tryCompare(chip, "text", "电子表格");
            tryVerify(() => !menu.visible);
            control("chip-compactMenu").click();
            mouseClick(chip, 5, 24);
            tryVerify(() => menu.opened);
            keyClick(Qt.Key_Escape);
            tryVerify(() => !menu.visible);
            control("chip-input").click();
            verify(chip.input && chip.hasAvatar && chip.split);
            mouseClick(findChild(chip, "chipAction"));
            verify(!chip.visible);
            mouseClick(control("chipRestore"));
            verify(chip.visible);
            control("chip-avatar").click();
            verify(!chip.hasAvatar && chip.iconName.length > 0);
            control("chip-filter").click();
            control("chip-none").click();
            control("chip-elevated").click();
            control("chip-rtl").click();
            gallery.width = 900;
            tryVerify(() => chip.elevated && chip.mirrored && !chip.hasTrailing);
            const a = control("filterChip-0"), b = control("filterChip-1");
            tryVerify(() => control("filterChip-5").y > a.y);
            mouseClick(b);
            verify(a.checked && b.checked);
            control("chip-single").click();
            compare(a.Accessible.role, Accessible.RadioButton);
            mouseClick(b);
            verify(!a.checked && b.checked);
            const recipient = control("recipient-0");
            recipient.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Delete);
            tryVerify(() => !findChild(gallery, "recipient-3"));
            compare(control("recipient-0").text, "陈青");
            control("chipReset").click();
            tryVerify(() => !!findChild(gallery, "recipient-3"));
        }
    }
}
