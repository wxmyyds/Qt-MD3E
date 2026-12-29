import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme
import QtMD3E.Gallery

Item {
    width: 1160
    height: 860
    Gallery { id: gallery; anchors.fill: parent; currentId: "Switch" }
    TestCase {
        name: "GallerySwitch"
        when: windowShown

        function get(name) {
            const item = findChild(gallery, name);
            verify(!!item, name);
            return item;
        }

        function test_preview() {
            const notifications = get("notificationSwitch");
            const sound = get("soundSwitch");
            const vibration = get("vibrationSwitch");
            const row = get("vibrationRow");
            tryVerify(() => [notifications, sound, vibration].every(item => item instanceof M.Switch && item.visible));
            compare(notifications.width, 52);
            compare(notifications.height, 48);
            compare(notifications.Accessible.name, "允许通知");
            verify(notifications.checked && notifications.thumbContent === null);
            compare(get("soundIcon").text, "check");
            compare(get("soundIcon").iconSize, Appearance.switchControl.iconSize);
            compare(get("soundIcon").color, Theme.colors.onPrimaryContainer);
            compare(get("vibrationIcon").text, "close");
            verify(vibration.onCheckedChange === null);

            mouseClick(sound);
            verify(!sound.checked && !get("switch-sound").checked);
            verify(sound.thumbContent === null);
            get("switch-sound").click();
            verify(sound.checked);
            compare(get("soundIcon").text, "check");

            mousePress(row, 10, row.height / 2);
            verify(vibration.interactionSource.pressed);
            mouseRelease(row, 10, row.height / 2);
            verify(!vibration.interactionSource.pressed);
            verify(vibration.checked && get("switch-vibrate").checked);
            compare(get("vibrationIcon").text, "check");
            mouseClick(vibration);
            verify(!row.checked && !vibration.checked);
            compare(get("vibrationIcon").text, "close");

            mouseClick(notifications);
            verify(!get("switch-checked").checked && !sound.enabled && !row.enabled);
            mouseClick(sound);
            mouseClick(row);
            verify(sound.checked && !vibration.checked);
            get("switch-checked").click();
            verify(notifications.checked && sound.enabled && row.enabled);
            get("switch-enabled").click();
            mouseClick(notifications);
            verify(!notifications.enabled && !sound.enabled && !row.enabled && notifications.checked);
            get("switch-enabled").click();
            findChild(notifications, "switchInput").forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Space);
            verify(!notifications.checked && !row.enabled);
            keyClick(Qt.Key_Space);
            verify(notifications.checked && row.enabled);

            get("switch-rtl").click();
            tryVerify(() => row.mirrored && vibration.x === 0 && notifications.x === 0 && sound.x === 0);
            mouseClick(vibration);
            verify(vibration.checked && row.checked);
            tryCompare(get("vibrationIcon"), "color", vibration.colors.checkedIconColor);
            row.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Return);
            verify(!vibration.checked && !get("switch-vibrate").checked);
        }
    }
}
