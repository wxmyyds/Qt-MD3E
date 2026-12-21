import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

T.Control {
    id: root
    default property alias content: main.body
    property string variant: "basic"
    property string title: ""
    property string supportingText: ""
    property string iconName: ""
    property string confirmText: variant === "fullScreen" ? qsTr("Save") : qsTr("OK")
    property string cancelText: qsTr("Cancel")
    property string closeText: qsTr("Close")
    property bool alert: false
    property bool dismissOnClickOutside: false
    property bool confirmEnabled: true
    property var validate: null
    property bool dirty: false
    property string discardTitle: qsTr("Discard changes?")
    property string discardText: qsTr("Discard")
    property string keepEditingText: qsTr("Keep editing")
    property real preferredWidth: Appearance.dialog.preferredWidth
    property color containerColor: Theme.colors.surfaceContainerHigh
    property color fullScreenColor: Theme.colors.surface
    property color scrolledHeaderColor: Theme.colors.surfaceContainer
    property color titleColor: Theme.colors.onSurface
    property color supportingColor: Theme.colors.onSurfaceVariant
    property color iconColor: Theme.colors.secondary
    property color actionColor: Theme.colors.primary
    property color dividerColor: Theme.colors.outline
    property color scrimColor: Theme.colors.scrim
    readonly property bool fullScreen: variant === "fullScreen" && Window.width < Appearance.dialog.compactLimit
    readonly property bool opened: main.opened
    readonly property bool valid: (variant === "basic" || (variant === "fullScreen" && !alert && closeText.trim().length > 0))
        && (title.trim().length > 0 || supportingText.trim().length > 0 || Accessible.name.trim().length > 0)
        && main.labelsValid && (!alert || confirmEnabled || cancelText.length > 0)
        && (variant !== "fullScreen" || (discardTitle.trim().length > 0 && discard.labelsValid))
        && (validate === null || typeof validate === "function")
    signal accepted()
    signal rejected()
    signal closed()
    implicitWidth: 0
    implicitHeight: 0
    focusPolicy: Qt.NoFocus
    Accessible.ignored: true

    function open() {
        if (valid && enabled && visible && Window.window && !main.visible)
            main.present();
    }
    function accept() {
        if (!main.interactive || discard.visible || !confirmEnabled) return;
        if (validate !== null && !validate()) return;
        main.finish(true);
    }
    function reject() {
        if (!main.interactive || discard.visible) return;
        if (variant === "fullScreen" && dirty) discard.present();
        else main.finish(false);
    }
    function dismiss() {
        if (discard.visible) discard.finish(false);
        if (main.visible) main.finish(false);
    }
    onEnabledChanged: if (!enabled) dismiss()
    onVisibleChanged: if (!visible) dismiss()
    onValidChanged: if (!valid) dismiss()

    DialogPopup {
        id: main
        owner: root
        onConfirmed: root.accept()
        onCanceled: root.reject()
        onResolved: ok => { if (ok) root.accepted(); else root.rejected(); }
        onClosed: root.closed()
    }
    DialogPopup {
        id: discard
        owner: root
        prompt: true
        onConfirmed: finish(true)
        onCanceled: finish(false)
        onClosed: if (acceptedResult) main.finish(false)
    }
}
