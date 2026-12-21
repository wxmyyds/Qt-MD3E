import QtQuick
import QtQuick.Templates as T
import MD3E.Theme
import MD3E.Color

T.Control {
    id: root
    property string variant: "scroll"
    property bool modal: false
    property string time: "00:00"
    property string hourCycle: "auto"
    property string confirmText: qsTr("OK")
    property string cancelText: qsTr("Cancel")
    property color containerColor: Theme.colors.surfaceContainer
    property color fieldColor: Theme.colors.surfaceContainerLowest
    property color contentColor: Theme.colors.onSurface
    property color accentColor: Theme.colors.primary
    property color selectedContentColor: Theme.colors.onPrimary
    property color periodColor: Theme.colors.primaryContainer
    property color periodContentColor: Theme.colors.onPrimaryContainer
    property color focusIndicatorColor: Theme.colors.secondary
    readonly property bool twelve: hourCycle === "h12" || (hourCycle === "auto" && /ap/i.test(locale.timeFormat(Locale.ShortFormat)))
    readonly property bool valid: ["scroll", "input", "dial"].includes(variant) && (modal || variant !== "dial")
        && ["auto", "h12", "h24"].includes(hourCycle) && /^(?:[01][0-9]|2[0-3]):[0-5][0-9]$/.test(time)
    readonly property bool opened: popup.opened
    signal accepted()
    signal rejected()
    visible: valid
    focusPolicy: Qt.NoFocus
    Accessible.ignored: true
    implicitWidth: modal ? 0 : implicitContentWidth
    implicitHeight: modal ? 0 : implicitContentHeight
    onEnabledChanged: if (!enabled) reject()
    onVisibleChanged: if (!visible) reject()
    onValidChanged: if (!valid) reject()
    onVariantChanged: reject()
    onModalChanged: reject()
    onHourCycleChanged: reject()
    onLocaleChanged: reject()

    function open() {
        if (!modal || !enabled || !visible || !valid || popup.visible || !Window.window) return;
        const opener = Window.window.activeFocusItem;
        const keyboard = opener instanceof T.AbstractButton && opener.visualFocus;
        popup.committed = false;
        dialog.active = true;
        popup.open();
        Qt.callLater(dialog.item.focusHour, keyboard);
    }
    function accept() {
        if (!popup.visible || popup.committed || !dialog.item || !dialog.item.ready) return;
        popup.committed = true;
        time = dialog.item.result;
        popup.close();
        accepted();
    }
    function reject() { if (popup && popup.visible) popup.close(); }

    Component {
        id: panel
        TimePanel {
            picker: root
            LayoutMirroring.enabled: root.mirrored
            LayoutMirroring.childrenInherit: true
        }
    }
    contentItem: Loader {
        active: !root.modal && root.valid
        sourceComponent: panel
        opacity: enabled ? 1 : Appearance.timePicker.disabledOpacity
    }
    T.Popup {
        id: popup
        objectName: "timePopup"
        property bool committed: false
        parent: root.T.Overlay.overlay
        anchors.centerIn: parent
        modal: true; focus: true; dim: true
        padding: 0; margins: 0
        width: dialog.item ? dialog.item.implicitWidth : 0
        height: dialog.item ? dialog.item.implicitHeight : 0
        Behavior on width { enabled: popup.opened; TimeMotion { spatial: true } }
        Behavior on height { enabled: popup.opened; TimeMotion { spatial: true } }
        closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside
        T.Overlay.modal: Rectangle {
            color: ColorScheme.applyAlpha(Theme.colors.scrim, Appearance.timePicker.scrimOpacity)
            Behavior on opacity { TimeMotion {} }
        }
        enter: Transition {
            TimeMotion { property: "opacity"; from: 0; to: 1 }
            TimeMotion { property: "scale"; from: Appearance.timePicker.enterScale; to: 1; spatial: true }
        }
        exit: Transition {
            TimeMotion { property: "opacity"; to: 0 }
            TimeMotion { property: "scale"; to: Appearance.timePicker.enterScale }
        }
        onAboutToHide: if (!committed) root.rejected()
        onClosed: dialog.active = false
        background: Rectangle { radius: Appearance.timePicker.modalRadius; color: root.containerColor }
        contentItem: Loader {
            id: dialog
            active: false; clip: true
            sourceComponent: panel
        }
    }
}
