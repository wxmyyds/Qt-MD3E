import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Components as M
import QtMD3E.Gallery

Item {
    width: 1160; height: 860
    Gallery { id: gallery; width: parent.width; height: parent.height; currentId: "ScrollField" }
    TestCase {
        name: "GalleryScrollField"
        when: windowShown
        function get(name) {
            const item = findChild(gallery, name);
            verify(!!item, name);
            return item;
        }
        function cleanup() { Theme.reset(); }
        function test_preview() {
            const value = get("scrollValue"), unit = get("scrollUnit");
            const number = get("scrollValueEdit"), word = get("scrollUnitEdit");
            const toggle = get("scrollField-switch"), enabled = get("scrollField-enabled");
            const page = get("componentPage");
            tryVerify(() => value.visible && unit.visible && value.height === 200 && unit.height === 200);
            verify(value instanceof M.ScrollField && unit instanceof M.ScrollField);
            compare(value.shape, M.ScrollFieldDefaults.shape);
            compare(value.state.selectedOption, 7);
            compare(unit.fieldAccessibilityDescription(unit.state.selectedOption), "minutes");
            compare(unit.width, Appearance.scrollField.minWidths[2]);
            toggle.click();
            tryVerify(() => number.activeFocus);
            keyClick(Qt.Key_8); keyClick(Qt.Key_Enter);
            tryVerify(() => value.activeFocus && !number.visible);
            compare(value.state.selectedOption, 8);
            const valueRing = findChild(value, "scrollFocus");
            verify(!valueRing.visible && !value.visualFocus);
            keyClick(Qt.Key_Down);
            tryVerify(() => valueRing.visible && value.state.selectedOption === 9 && !value.state.isScrollInProgress);
            value.state.scrollToOption(59);
            keyClick(Qt.Key_Down);
            tryVerify(() => value.state.selectedOption === 0 && !value.state.isScrollInProgress);
            compare(value.state.targetOption, 0);
            keyClick(Qt.Key_Space);
            tryVerify(() => number.activeFocus && !value.visible && !unit.visible);
            for (const mode of ["light", "dark"]) {
                Theme.setThemeMode(mode);
                compare(number.color, Theme.colors.primary);
                compare(word.background.color, Theme.colors.surfaceContainerLowest);
                compare(word.background.border.color, Theme.colors.primary);
                compare(word.background.border.width, 2);
                compare(word.background.radius, 16);
            }
            keyClick(Qt.Key_6); keyClick(Qt.Key_0); keyClick(Qt.Key_Return);
            const error = get("scrollValueError");
            tryVerify(() => number.activeFocus && error.visible && error.y >= number.y + number.height);
            compare(value.state.selectedOption, 0);
            keyClick(Qt.Key_4); keyClick(Qt.Key_2);
            verify(!error.visible);
            keyClick(Qt.Key_Tab);
            tryVerify(() => word.activeFocus);
            word.selectAll(); keyClick(Qt.Key_X);
            toggle.click();
            verify(get("scrollUnitError").visible && word.activeFocus);
            compare(value.state.selectedOption, 0);
            compare(unit.state.selectedOption, 1);
            keyClick(Qt.Key_H);
            compare(word.selectedText, "ours");
            keyClick(Qt.Key_Backspace); compare(word.text, "h");
            keyClick(Qt.Key_O);
            compare(word.text, "hours");
            compare(word.selectedText, "urs");
            keyClick(Qt.Key_Return);
            tryVerify(() => unit.activeFocus && !word.visible);
            verify(!findChild(unit, "scrollFocus").visible && !unit.visualFocus);
            compare(value.state.selectedOption, 42);
            compare(unit.state.selectedOption, 2);
            verify(get("scrollFieldResult").text.endsWith(" hours"));
            keyClick(Qt.Key_Return);
            tryVerify(() => word.activeFocus);
            keyClick(Qt.Key_D); compare(word.text, "days");
            keyClick(Qt.Key_Escape);
            compare(unit.state.selectedOption, 2);
            verify(unit.visible && !word.visible);
            enabled.click();
            verify(!value.enabled && !unit.enabled && !toggle.enabled);
            enabled.click(); toggle.click(); enabled.click();
            verify(number.visible && !number.enabled && !word.enabled);
            compare(number.opacity, Appearance.scrollField.disabledOpacity);
            enabled.click(); get("scrollField-cancel").click();
            get("scrollField-compact").click();
            tryVerify(() => value.height === M.ScrollFieldDefaults.scrollFieldHeight && unit.height === M.ScrollFieldDefaults.scrollFieldHeight);
            compare(value.height, 120);
            compare(value.state.selectedOption, 42);
            compare(unit.state.selectedOption, 2);
            get("scrollField-rtl").click();
            tryVerify(() => value.mapToItem(page, 0, 0).x > unit.mapToItem(page, 0, 0).x);
            gallery.width = 900; gallery.height = 560;
            tryVerify(() => unit.mapToItem(page, 0, 0).y >= value.mapToItem(page, 0, value.height).y);
            for (const wheel of [value, unit]) {
                verify(wheel.mapToItem(page, 0, 0).x >= 0);
                verify(wheel.mapToItem(page, wheel.width, 0).x <= page.availableWidth + 1);
            }
            unit.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Enter); keyClick(Qt.Key_X);
            const unitError = get("scrollUnitError");
            tryVerify(() => unitError.visible && unitError.lineCount > 1);
            verify(unitError.mapToItem(page, 0, 0).x >= 0);
            verify(unitError.mapToItem(page, unitError.width, 0).x <= page.availableWidth + 1);
        }
    }
}
