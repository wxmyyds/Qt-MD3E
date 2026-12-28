pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

Rectangle {
    id: scene
    width: 800; height: 600
    color: Theme.colors.surface

    M.Button { id: trigger; x: 24; y: 24; onClick: () => suite.dialog.visibleInOverlay = true; Text { text: "Open" } }

    Component {
        id: alertFactory
        M.AlertDialog {
            id: dlg
            property int commits: 0
            property int dismisses: 0
            property string confirmLabel: "Confirm"
            property string dismissLabel: "Cancel"
            property bool hasIcon: false
            onDismissRequest: () => ++dismisses
            icon: dlg.hasIcon ? iconComp : null
            title: Text { objectName: "dlgTitleText"; text: "Save changes?" }
            text: Text { objectName: "dlgBodyText"; text: "The current version will be replaced." }
            confirmButton: M.TextButton {
                objectName: "dlgConfirmBtn"
                onClick: () => { ++dlg.commits; dlg.visibleInOverlay = false; }
                Text { text: dlg.confirmLabel }
            }
            dismissButton: M.TextButton {
                objectName: "dlgDismissBtn"
                onClick: () => { ++dlg.dismisses; dlg.visibleInOverlay = false; }
                Text { text: dlg.dismissLabel }
            }
        }
    }
    Component { id: iconComp; MaterialSymbol { objectName: "dlgSymbol"; text: "delete" } }

    Component {
        id: basicFactory
        M.BasicAlertDialog {
            id: bdlg
            property int dismisses: 0
            onDismissRequest: () => ++dismisses
            Rectangle {
                objectName: "customCard"
                width: 320; height: 180
                radius: 28
                color: Theme.colors.surfaceContainerHigh
                M.Button {
                    objectName: "customClose"
                    anchors.centerIn: parent
                    onClick: () => bdlg.visibleInOverlay = false
                    Text { text: "Done" }
                }
            }
        }
    }

    TestCase {
        id: suite
        name: "Dialog"
        when: windowShown
        property var dialog: null
        readonly property var win: scene.Window.window

        function init() {
            dialog = createTemporaryObject(alertFactory, scene);
            verify(!!dialog);
        }
        function cleanup() {
            if (dialog) dialog.visibleInOverlay = false;
            tryVerify(() => !findChild(win.contentItem, "alertDialogSurface")?.visible);
            win.width = 800; win.height = 600;
            Theme.reset();
        }
        function get(name) {
            const o = findChild(win.contentItem, name);
            verify(!!o, name);
            return o;
        }
        function show() {
            dialog.visibleInOverlay = true;
            tryCompare(dialog, "opened", true);
        }

        function test_alertDialogAnatomyAndColors_data() {
            return [{ tag: "light", rtl: false }, { tag: "dark", rtl: true }];
        }
        function test_alertDialogAnatomyAndColors(data) {
            Theme.setThemeMode(data.tag);
            dialog.LayoutMirroring.enabled = data.rtl;
            dialog.hasIcon = true;
            show();
            const surf = get("alertDialogSurface");
            const title = get("dlgTitleText");
            const body = get("dlgBodyText");
            const sym = get("dlgSymbol");
            const ok = get("dlgConfirmBtn");
            const cancel = get("dlgDismissBtn");

            verify(surf.width >= 280 && surf.width <= 560);
            verify(surf.height > 0);
            verify(ok.mapToItem(surf, 0, ok.height).y <= surf.height - 23);
            compare(surf.radius, 28);
            compare(surf.color, Theme.colors.surfaceContainerHigh);
            compare(sym.color, Theme.colors.secondary);
            compare(sym.iconSize, 24);
            compare(title.color, Theme.colors.onSurface);
            compare(title.horizontalAlignment, Text.AlignHCenter);
            compare(body.color, Theme.colors.onSurfaceVariant);
            compare(ok.mapToItem(surf, 0, 0).x < cancel.mapToItem(surf, 0, 0).x, data.rtl);

            dialog.enabled = false;
            tryCompare(dialog, "visibleInOverlay", false);
        }

        function test_stackedLongActions() {
            win.width = 320;
            dialog.confirmLabel = "Remove all notifications from the current activity list";
            dialog.dismissLabel = "Return to the activity list without changing anything";
            show();
            const ok = get("dlgConfirmBtn"), cancel = get("dlgDismissBtn");
            verify(ok.mapToItem(win.contentItem, 0, 0).y !== cancel.mapToItem(win.contentItem, 0, 0).y);
            mouseClick(cancel);
            tryCompare(dialog, "visibleInOverlay", false);
            compare(dialog.dismisses, 1);
        }

        function test_dismissPoliciesAndConfirm() {
            dialog.properties.dismissOnClickOutside = false;
            dialog.properties.dismissOnBackPress = false;
            show();
            mouseClick(scene, 8, 8);
            keyClick(Qt.Key_Escape);
            verify(dialog.opened);

            dialog.properties.dismissOnClickOutside = true;
            mouseClick(scene, 8, 8);
            tryCompare(dialog, "visibleInOverlay", false);
            compare(dialog.dismisses, 1);

            show();
            mouseClick(get("dlgConfirmBtn"));
            tryCompare(dialog, "visibleInOverlay", false);
            compare(dialog.commits, 1);
        }

        function test_openCloseAndDismiss() {
            dialog.open();
            tryCompare(dialog, "opened", true);
            verify(dialog.visibleInOverlay);
            dialog.close();
            tryCompare(dialog, "opened", false);
            tryVerify(() => !findChild(win.contentItem, "alertDialogSurface")?.visible);
            compare(dialog.dismisses, 0);
            dialog.open();
            tryCompare(dialog, "opened", true);
            keyClick(Qt.Key_Escape);
            tryCompare(dialog, "dismisses", 1);
            verify(!dialog.visibleInOverlay);
        }

        function test_basicAlertDialog() {
            const b = createTemporaryObject(basicFactory, scene);
            b.visibleInOverlay = true;
            tryCompare(b, "opened", true);
            const card = get("customCard");
            compare(card.width, 320);
            compare(card.radius, 28);
            keyClick(Qt.Key_Escape);
            tryCompare(b, "visibleInOverlay", false);
            compare(b.dismisses, 1);
        }
    }
}
