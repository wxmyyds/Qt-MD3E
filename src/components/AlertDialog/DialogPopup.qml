import QtQuick
import QtQuick.Templates as T

T.Dialog {
    property var dismissRequest: null
    property QtObject properties: QtObject {
        property bool dismissOnBackPress: true
        property bool dismissOnClickOutside: true
    }

    anchors.centerIn: parent
    modal: true
    dim: true
    focus: true
    closePolicy: {
        let policy = T.Popup.NoAutoClose;
        if (properties?.dismissOnBackPress ?? true) policy |= T.Popup.CloseOnEscape;
        if (properties?.dismissOnClickOutside ?? true) policy |= T.Popup.CloseOnPressOutside;
        return policy;
    }

    // Native rejection distinguishes Esc/outside presses from close() without
    // assigning to visible and removing the host's binding. Notify after exit.
    property bool pendingDismissal: false
    onRejected: pendingDismissal = true
    onAboutToShow: pendingDismissal = false
    onClosed: {
        if (!pendingDismissal) return;
        pendingDismissal = false;
        if (typeof dismissRequest === "function") dismissRequest();
    }
}
