import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

T.Control {
    id: root
    required property Item panel
    readonly property Item picker: panel.picker
    readonly property QtObject metrics: panel.metrics
    readonly property bool hours: panel.hours
    readonly property int count: hours ? (panel.twelve ? 12 : 24) : 60
    readonly property int current: hours ? panel.hour % count : panel.minute
    readonly property real outer: (width - metrics.handle) / 2 - metrics.focusOffset
    readonly property real inner: outer - metrics.handle * 0.75
    property int cursor: 0
    property int preview: -1
    readonly property int indicated: preview >= 0 ? preview : current
    readonly property int divisions: hours ? 12 : 60
    implicitWidth: metrics.dialSize; implicitHeight: implicitWidth
    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.Dial
    Accessible.name: hours ? qsTr("Hour %1").arg(label(cursor)) : qsTr("Minute %1 of 60").arg(cursor)
    Accessible.onIncreaseAction: move(1)
    Accessible.onDecreaseAction: move(-1)
    Accessible.onPressAction: choose(cursor, true)
    function label(n) { return hours && panel.twelve ? (n || 12) : n; }
    function angle(n) { return Math.PI * 2 * n / divisions; }
    function ring(n) { return hours && n >= 12 ? inner : outer; }
    function begin() { cursor = 0; forceActiveFocus(Qt.TabFocusReason); }
    function move(delta) { cursor = (cursor + delta + count) % count; }
    function choose(n, keyboard) {
        panel.setValue(hours, label(n));
        if (hours) { panel.hours = false; cursor = 0; }
        else if (keyboard) panel.focusField(false);
    }
    function at(x, y) {
        const dx = x - width / 2, dy = y - height / 2;
        const radius = Math.hypot(dx, dy);
        const n = Math.round(Math.atan2(dx, -dy) * divisions / (2 * Math.PI));
        return (n + divisions) % divisions + (count === 24 && radius < (outer + inner) / 2 ? 12 : 0);
    }
    onActiveFocusChanged: if (visualFocus) cursor = 0
    onCountChanged: cursor = 0
    Keys.onPressed: event => {
        focusReason = Qt.TabFocusReason;
        if (event.key === Qt.Key_Left || event.key === Qt.Key_Up) move(-1);
        else if (event.key === Qt.Key_Right || event.key === Qt.Key_Down) move(1);
        else if ([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key)) choose(cursor, true);
        else return;
        event.accepted = true;
    }
    background: Rectangle { radius: width / 2; color: root.picker.fieldColor }
    contentItem: Item {
        LayoutMirroring.enabled: false
        LayoutMirroring.childrenInherit: true
        Item {
            id: hand
            anchors.centerIn: parent
            property real length: root.ring(root.indicated)
            rotation: root.indicated * 360 / root.divisions
            Behavior on rotation {
                enabled: !pointer.pressed && root.picker.opened
                RotationAnimation {
                    direction: RotationAnimation.Shortest; duration: root.metrics.spatialDuration
                    easing.type: Appearance.animation.expressiveFastSpatial.type
                    easing.bezierCurve: Appearance.animation.expressiveFastSpatial.bezierCurve
                }
            }
            Behavior on length { enabled: !pointer.pressed; TimeMotion { spatial: true } }
            Rectangle {
                objectName: "timeTrack"
                antialiasing: true
                width: root.metrics.track; height: hand.length; x: -width / 2; y: -height
                color: root.picker.accentColor
            }
            Rectangle {
                anchors.centerIn: parent; width: root.metrics.center; height: width; radius: width / 2
                color: root.picker.accentColor
            }
            Rectangle {
                objectName: "timeHandle"
                width: root.metrics.handle; height: width; radius: width / 2
                x: -width / 2; y: -hand.length - radius; color: root.picker.accentColor
                Rectangle {
                    anchors.centerIn: parent; visible: !root.hours && root.indicated % 5 !== 0
                    width: root.metrics.center; height: width; radius: width / 2; color: root.picker.selectedContentColor
                }
            }
        }
        Repeater {
            model: root.hours ? root.count : 12
            delegate: Text {
                required property int index
                readonly property int n: root.hours ? index : index * 5
                width: root.metrics.handle; height: width
                x: (root.width - width) / 2 + Math.sin(root.angle(n)) * root.ring(n)
                y: (root.height - height) / 2 - Math.cos(root.angle(n)) * root.ring(n)
                text: !root.hours || (root.count === 24 && !n) ? root.panel.digits(n) : root.label(n).toLocaleString(root.picker.locale, 'f', 0)
                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                font.family: Typography.bodyLarge.family; font.pixelSize: Typography.bodyLarge.pixelSize
                // Contrast follows the rendered handle, even while crossing another label.
                readonly property real separation: Math.hypot(Math.sin(root.angle(n)) * root.ring(n) - Math.sin(hand.rotation * Math.PI / 180) * hand.length,
                    Math.cos(root.angle(n)) * root.ring(n) - Math.cos(hand.rotation * Math.PI / 180) * hand.length)
                color: separation < root.metrics.handle / 2 ? root.picker.selectedContentColor : root.picker.contentColor
                Accessible.role: Accessible.Button
                Accessible.name: root.hours ? (root.count === 12 ? qsTr("Hour %1 of 12").arg(root.label(n)) : qsTr("Hour %1").arg(n)) : qsTr("Minute %1 of 60").arg(n)
                Accessible.selected: root.current === n
                Accessible.onPressAction: root.choose(n, false)
            }
        }
        Rectangle {
            readonly property int n: root.visualFocus ? root.cursor : pointer.hoverValue
            visible: n >= 0
            width: root.metrics.handle; height: width; radius: width / 2
            x: (root.width - width) / 2 + Math.sin(root.angle(n)) * root.ring(n)
            y: (root.height - height) / 2 - Math.cos(root.angle(n)) * root.ring(n)
            color: "transparent"; border.width: root.visualFocus ? root.metrics.focusThickness : 0
            border.color: root.picker.focusIndicatorColor
            StateLayer {
                anchors.fill: parent; layerRadius: parent.radius
                color: parent.n === root.indicated ? root.picker.selectedContentColor : root.picker.contentColor
                hovered: pointer.containsMouse; focused: root.visualFocus
            }
        }
        MouseArea {
            id: pointer
            property point origin
            property bool dragging: false
            function minuteOrHour(x, y) {
                const n = root.at(x, y);
                return root.hours || dragging ? n : (Math.round(n / 5) * 5) % 60;
            }
            anchors.fill: parent; hoverEnabled: true
            readonly property int hoverValue: containsMouse && Math.hypot(mouseX - width / 2, mouseY - height / 2) <= width / 2 ? root.at(mouseX, mouseY) : -1
            onPressed: mouse => {
                const r = Math.hypot(mouse.x - width / 2, mouse.y - height / 2);
                if (r > width / 2 || r < root.inner - root.metrics.handle / 2) { mouse.accepted = false; return; }
                root.forceActiveFocus(Qt.MouseFocusReason); root.focusReason = Qt.MouseFocusReason;
                origin = Qt.point(mouse.x, mouse.y);
                dragging = false;
                root.preview = minuteOrHour(mouse.x, mouse.y);
            }
            onPositionChanged: mouse => {
                if (!pressed) return;
                if (Math.hypot(mouse.x - origin.x, mouse.y - origin.y) > Qt.styleHints.startDragDistance)
                    dragging = true;
                root.preview = minuteOrHour(mouse.x, mouse.y);
            }
            onReleased: { root.choose(root.preview, false); root.preview = -1; }
            onCanceled: root.preview = -1
        }
    }
}
