import QtQuick
import QtQuick.Templates as T
import MD3E.Theme
import MD3E.Color

T.Control {
    id: root
    property string variant: "docked"
    property string selectionMode: "single"
    property string date: ""
    property string endDate: ""
    property string minimumDate: ""
    property string maximumDate: ""
    property string label: range ? qsTr("Select dates") : qsTr("Select date")
    property string confirmText: range ? qsTr("Save") : qsTr("OK")
    property string cancelText: qsTr("Cancel")
    property color containerColor: Theme.colors.surfaceContainerHigh
    property color fieldBackgroundColor: Theme.colors.surface
    property color contentColor: Theme.colors.onSurface
    property color accentColor: Theme.colors.primary
    property color selectedContentColor: Theme.colors.onPrimary
    property color rangeColor: Theme.colors.secondaryContainer
    property color rangeContentColor: Theme.colors.onSecondaryContainer
    property color focusIndicatorColor: Theme.colors.secondary
    readonly property bool docked: variant === "docked"
    readonly property bool range: selectionMode === "range"
    readonly property bool opened: popup.opened
    readonly property bool valid: ["docked", "modal", "input"].includes(variant)
        && (selectionMode === "single" || (!docked && range)) && dates.valid
        && (!date || dates.allowed(date)) && (!range || !endDate || (date !== "" && dates.allowed(endDate) && endDate >= date))
    signal accepted()
    signal rejected()
    implicitWidth: docked ? 280 : 0
    implicitHeight: docked ? editor.implicitHeight + 8 : 0
    visible: valid
    focusPolicy: Qt.NoFocus
    Accessible.ignored: true
    onVisibleChanged: if (!visible) reject()
    onEnabledChanged: if (!enabled) reject()
    onValidChanged: if (!valid) reject()
    onVariantChanged: reject()
    onSelectionModeChanged: reject()
    onMinimumDateChanged: reject()
    onMaximumDateChanged: reject()
    function open() {
        if (!valid || !enabled || !visible || popup.visible || !Window.window) return;
        if (docked) editor.finish();
        dates.reset();
        popup.committed = false;
        panel.active = true;
        popup.open();
    }
    function accept() {
        if (!popup.visible || popup.committed || !panel.item || !panel.item.prepare() || !dates.complete) return;
        popup.committed = true;
        if (range) endDate = "";
        date = dates.start;
        if (range) endDate = dates.end;
        if (docked) editor.reset();
        popup.close();
        accepted();
    }
    function reject() { if (popup && popup.visible) popup.close(); }
    DateModel { id: dates; picker: root }
    topPadding: docked ? 8 : 0
    contentItem: DateField {
        id: editor
        objectName: "dateField"
        visible: root.docked
        LayoutMirroring.enabled: root.mirrored
        LayoutMirroring.childrenInherit: true
        opacity: enabled ? 1 : Appearance.datePicker.disabledOpacity
        calendar: dates; label: root.label; value: root.date; docked: true
        onFinished: result => {
            if (root.date !== result) { root.date = result; root.accepted(); }
        }
    }
    T.Popup {
        id: popup
        objectName: "datePopup"
        property bool committed: false
        readonly property bool full: root.range && panel.item && !panel.item.inputMode
        readonly property Item overlay: root.T.Overlay.overlay
        readonly property real anchorTop: root.docked && overlay && panel.active ? root.mapToItem(overlay, 0, 0).y : 0
        readonly property real below: overlay ? overlay.height - anchorTop - root.height : 0
        readonly property real preferred: panel.item ? panel.item.implicitHeight : 0
        readonly property bool above: root.docked && below < preferred && anchorTop > below
        parent: root.docked ? root : overlay
        x: root.docked ? (root.mirrored ? root.width - width : 0) : parent ? Math.round((parent.width - width) / 2) : 0
        y: root.docked ? (above ? -height : root.height) : parent ? Math.round((parent.height - height) / 2) : 0
        width: full && overlay ? overlay.width : Math.min(Appearance.datePicker.width, overlay ? overlay.width : Infinity)
        height: !overlay ? 0 : full ? overlay.height : Math.min(preferred, root.docked ? Math.max(anchorTop, below) : overlay.height)
        margins: 0; padding: 0
        modal: !root.docked; dim: modal; focus: true
        closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside
        T.Overlay.modal: Rectangle { color: ColorScheme.applyAlpha(Theme.colors.scrim, Appearance.datePicker.scrimOpacity) }
        enter: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Appearance.datePicker.duration } }
        exit: Transition { NumberAnimation { property: "opacity"; to: 0; duration: Appearance.datePicker.duration } }
        onAboutToShow: { scroll.contentY = 0; scroll.contentX = 0; }
        onOpened: if (panel.item) panel.item.focusCurrent()
        onAboutToHide: if (!committed) root.rejected()
        onClosed: panel.active = false
        background: Rectangle {
            color: root.containerColor
            radius: popup.full ? 0 : root.docked ? Appearance.datePicker.dockedRadius : Appearance.datePicker.modalRadius
        }
        contentItem: Flickable {
            id: scroll
            clip: true
            contentWidth: panel.width; contentHeight: panel.height
            boundsBehavior: Flickable.StopAtBounds
            interactive: contentHeight > height || contentWidth > width
            Loader {
                id: panel
                active: false
                width: Math.max(scroll.width, Appearance.datePicker.width)
                height: root.docked ? Math.max(scroll.height, Appearance.datePicker.dockedHeader + 2 * Appearance.datePicker.cell + 60)
                    : popup.full ? Math.max(scroll.height, 300) : popup.preferred
                sourceComponent: DatePanel {
                    calendar: dates
                    LayoutMirroring.enabled: root.mirrored
                    LayoutMirroring.childrenInherit: true
                    onInputModeChanged: { scroll.contentY = 0; scroll.contentX = 0; }
                }
            }
        }
    }
}
