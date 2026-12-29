pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T

Item {
    id: nav
    required property Item owner
    required property var targets
    property Item fallback: null
    property bool vertical: false
    property Item _lastFocus
    property bool _keyboard: false
    // Read the current visual tree at key time: Repeater can restack a delegate
    // after emitting childrenChanged, without changing the set of controls.
    function controls() {
        const result = [];
        function collect(item) {
            if (!item) return;
            if (item instanceof T.AbstractButton || item instanceof TextInput || item instanceof TextEdit) {
                result.push(item);
                return;
            }
            if (item.activeFocusOnTab && !(item instanceof FocusScope)) result.push(item);
            for (const child of item.children) collect(child);
        }
        for (const item of targets) collect(item);
        return result;
    }
    function keyboardFocus(item) {
        if (item instanceof T.Control) return item.visualFocus;
        return "focusReason" in item && [Qt.TabFocusReason, Qt.BacktabFocusReason, Qt.ShortcutFocusReason].includes(item.focusReason);
    }
    function contains(parent, item) {
        for (let p = item; p; p = p.parent) if (p === parent) return true;
        return false;
    }
    function exposed(item) {
        for (let p = item; p && p !== owner; p = p.parent)
            if ("_toolbarExposed" in p && !p._toolbarExposed) return false;
        return owner.visible && owner.enabled;
    }
    function reconcile() {
        const current = owner.Window.window?.activeFocusItem;
        const previous = current && contains(owner, current) ? current : (!current || !current.parent ? _lastFocus : null);
        if (!previous || exposed(previous)) return;
        const available = controls().filter(c => exposed(c) && c.enabled && c.visible);
        const target = fallback && exposed(fallback) ? available.find(c => contains(fallback, c)) : available[0];
        if (target) {
            target.forceActiveFocus(_keyboard ? Qt.TabFocusReason : Qt.OtherFocusReason);
            if (target instanceof T.Control) target.focusReason = _keyboard ? Qt.TabFocusReason : Qt.OtherFocusReason;
        } else {
            const next = previous.nextItemInFocusChain(true);
            if (next && !contains(owner, next)) next.forceActiveFocus(Qt.OtherFocusReason);
            else previous.focus = false;
        }
    }
    Connections {
        target: nav.owner.Window.window
        function onActiveFocusItemChanged() {
            const item = nav.owner.Window.window.activeFocusItem;
            if (item && nav.contains(nav.owner, item)) {
                nav._lastFocus = item;
                nav._keyboard = nav.keyboardFocus(item);
            } else if (item?.parent) nav._lastFocus = null;
        }
    }
    // Events from controls bubble to the owning toolbar, not to this helper.
    function navigate(event) {
        const focus = owner.Window.window?.activeFocusItem;
        if (!focus || "cursorPosition" in focus || (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) return;
        const forwardKey = vertical ? Qt.Key_Down : owner.LayoutMirroring.enabled ? Qt.Key_Left : Qt.Key_Right;
        const backwardKey = vertical ? Qt.Key_Up : owner.LayoutMirroring.enabled ? Qt.Key_Right : Qt.Key_Left;
        if (![forwardKey, backwardKey].includes(event.key)) return;
        const available = controls().filter(c => exposed(c) && c.visible && c.enabled);
        const at = available.indexOf(focus);
        if (at < 0) return;
        const forward = event.key === forwardKey;
        const next = available[(at + (forward ? 1 : -1) + available.length) % available.length];
        next.forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason);
        _keyboard = true;
        event.accepted = true;
    }
    Repeater {
        model: nav.controls()
        delegate: Item {
            required property var modelData
            Connections {
                target: modelData
                ignoreUnknownSignals: true
                function onFocusReasonChanged() { if (modelData.activeFocus) nav._keyboard = nav.keyboardFocus(modelData); }
            }
            PointHandler {
                parent: modelData
                target: null
                acceptedButtons: Qt.AllButtons
                onActiveChanged: {
                    if (!active) return;
                    nav._keyboard = false;
                    if (modelData instanceof T.Control) modelData.focusReason = Qt.MouseFocusReason;
                }
            }
            Binding { target: modelData.Accessible; property: "ignored"; when: !nav.exposed(modelData); value: true }
        }
    }
}
