import QtQuick
import QtTest
import MD3E.Components as M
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
            let chip = control("currentChip");
            const menu = control("chipMenu");
            const popup = findChild(menu, "dropdownMenuPopup");
            verify(chip instanceof M.FilterChip && chip.visible);
            verify(menu instanceof M.DropdownMenu);
            mouseClick(chip, 20, 24);
            verify(chip.selected && control("chip-checked").checked);
            compare(findChild(chip, "chipLeading").item.text, "check");
            mouseClick(findChild(chip, "chipAction"));
            tryVerify(() => popup.opened && menu.expanded);
            const win = gallery.Window.window.contentItem;
            tryVerify(() => !!findChild(win, "chipMenuItem-1"));
            mouseClick(findChild(win, "chipMenuItem-1"));
            tryCompare(chip.Accessible, "name", "电子表格");
            tryVerify(() => !popup.visible && !menu.expanded);
            control("chip-compactMenu").click();
            mouseClick(chip, 5, 24);
            tryVerify(() => popup.opened);
            const category = findChild(win, "chipMenuItem-1");
            verify(category.selected);
            compare(findChild(category, "menuItemLeading").item.text, "check");
            keyClick(Qt.Key_Escape);
            tryVerify(() => !popup.visible && !menu.expanded);
            control("chip-checked").click();
            control("chip-input").click();
            chip = control("currentChip");
            verify(chip instanceof M.InputChip && !!chip.avatar);
            mouseClick(findChild(chip, "chipAction"));
            verify(!chip.visible);
            mouseClick(control("chipRestore"));
            verify(chip.visible);
            control("chip-avatar").click();
            verify(!chip.avatar && !!chip.leadingIcon);
            control("chip-withIcon").click();
            control("chip-checked").click();
            verify(!control("chip-showCheckmark").visible);
            verify(chip.selected && !chip.leadingIcon);
            control("chip-withIcon").click();
            verify(control("chip-showCheckmark").visible);
            compare(findChild(chip, "chipLeading").item.text, "check");
            control("chip-checked").click();
            control("chip-filter").click();
            control("chip-none").click();
            control("chip-elevated").click();
            chip = control("currentChip");
            control("chip-rtl").click();
            gallery.width = 900;
            tryVerify(() => chip instanceof M.ElevatedFilterChip && chip.mirrored && !chip.trailingIcon);
            control("chip-dragged").click();
            verify(chip.interactionSource.dragged);
            control("chip-dragged").click();
            const a = control("filterChip-0"), b = control("filterChip-1");
            tryVerify(() => control("filterChip-5").y > a.y);
            mouseClick(b);
            verify(a.selected && b.selected);
            control("chip-single").click();
            compare(a.Accessible.role, Accessible.RadioButton);
            mouseClick(b);
            verify(!a.selected && b.selected);
            const recipient = control("recipient-0");
            verify(recipient instanceof M.InputChip);
            recipient.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Delete);
            tryVerify(() => !findChild(gallery, "recipient-3"));
            compare(findChild(control("recipient-0"), "chipLabel").item.text, "陈青");
            control("chipReset").click();
            tryVerify(() => !!findChild(gallery, "recipient-3"));
        }
    }
}
