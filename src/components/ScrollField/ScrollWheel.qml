import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

Item {
    id: wheel
    required property ScrollFieldState model
    required property T.Control host
    required property Component field
    required property RippleEffect ripple
    property real itemHeight: Appearance.scrollField.itemHeight
    readonly property bool pressed: pointer.pressed
    readonly property int sideCount: Math.ceil(height / (2 * itemHeight)) + 1
    readonly property int poolSize: sideCount * 2 + 1
    readonly property real position: model._position
    readonly property int centerPage: Math.round(position)
    readonly property real minimumHitHeight: 2 * Appearance.scrollField.minimumTarget + itemHeight

    // Recycle only off-screen slots, so each visible item keeps its selection animation.
    Item {
        anchors.fill: parent
        clip: true
        Repeater {
            model: wheel.model.itemCount > 0 ? wheel.poolSize : 0
            Item {
                id: slot
                required property int index
                readonly property int start: wheel.centerPage - wheel.sideCount
                readonly property int page: start + ((index - start) % wheel.poolSize + wheel.poolSize) % wheel.poolSize
                readonly property int option: wheel.model._wrap(page)
                readonly property bool current: page === wheel.centerPage
                property Item content
                width: wheel.width
                height: wheel.itemHeight
                y: (wheel.height - height) / 2 + (page - wheel.position) * height
                visible: wheel.model.itemCount > 1 || current
                function populate() {
                    if (content) content.destroy();
                    content = wheel.field.createObject(slot, {
                        index: Qt.binding(() => slot.option),
                        selected: Qt.binding(() => slot.current),
                        enabled: Qt.binding(() => wheel.host.enabled)
                    });
                    if (content) {
                        content.anchors.centerIn = slot;
                        content.Accessible.ignored = true;
                    }
                }
                Component.onCompleted: populate()
                Connections {
                    target: wheel
                    function onFieldChanged() { slot.populate(); }
                }
            }
        }
    }
    MouseArea {
        id: pointer
        // The host owns the full target, including the area outside a compact viewport.
        parent: wheel.host
        visible: wheel.visible
        z: 1
        anchors.centerIn: parent
        width: parent.width
        height: Math.max(parent.height, wheel.minimumHitHeight)
        preventStealing: true
        property real origin
        property real start
        property real remainder: 0
        onPressed: mouse => {
            wheel.host.forceActiveFocus(Qt.MouseFocusReason);
            wheel.host.focusReason = Qt.MouseFocusReason;
            wheel.model._snap.stop();
            origin = wheel.position;
            start = mouse.y;
            wheel.ripple.startAt(mouse.x, Math.max(0, Math.min(wheel.height, mouse.y + y)));
        }
        onPositionChanged: mouse => {
            if (!pressed || wheel.model.itemCount < 2) return;
            if (Math.abs(mouse.y - start) > Qt.styleHints.startDragDistance) wheel.model._dragging = true;
            if (wheel.model._dragging) wheel.model._position = origin + (start - mouse.y) / wheel.itemHeight;
        }
        onReleased: mouse => {
            wheel.ripple.finish();
            const offset = wheel.model._dragging || wheel.model.itemCount < 2 ? 0 : (mouse.y - height / 2) / wheel.itemHeight;
            wheel.model._settle(Math.round(wheel.position + offset));
        }
        onCanceled: {
            wheel.ripple.finish();
            wheel.model.scrollToOption(wheel.model._wrap(Math.round(origin)));
        }
        onWheel: event => {
            if (!event.pixelDelta.y && !event.angleDelta.y) { event.accepted = false; return; }
            if (wheel.host.activeFocus) wheel.host.focusReason = Qt.MouseFocusReason;
            remainder -= event.pixelDelta.y ? event.pixelDelta.y / wheel.itemHeight : event.angleDelta.y / 120;
            const steps = Math.trunc(remainder);
            if (steps) { wheel.model._step(steps); remainder -= steps; }
        }
        onEnabledChanged: if (!enabled) remainder = 0
    }
}
