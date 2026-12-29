pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

T.Control {
    id: root
    required property TimePickerState state
    required property TimePickerColors colors

    readonly property QtObject _spec: Appearance.timePicker
    readonly property bool _isHour: state ? state.selection === TimePickerSelectionMode.Hour : true
    readonly property bool _is24: state ? state.is24hour : false
    readonly property int _count: _isHour ? (_is24 ? 24 : 12) : 60
    readonly property int _divisions: _isHour ? 12 : 60
    readonly property int _current: {
        if (!state) return 0;
        if (!_isHour) return state.minute;
        return _is24 ? state.hour : (state.hour % 12);
    }
    readonly property real _outer: (width - _spec.handle) / 2 - _spec.focusOffset
    readonly property real _inner: _outer - _spec.handle * 0.75
    property int _preview: -1
    readonly property int _indicated: _preview >= 0 ? _preview : _current

    implicitWidth: _spec.dialSize
    implicitHeight: _spec.dialSize
    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.Dial
    Accessible.name: _isHour ? qsTr("Select hour") : qsTr("Select minute")

    function _angle(n) { return Math.PI * 2 * (n % _divisions) / _divisions; }
    function _ring(n) { return _isHour && _is24 && n >= 12 ? _inner : _outer; }
    function _labelText(n) {
        if (!_isHour || (_is24 && n === 0)) return String(n).padStart(2, "0");
        if (_isHour && !_is24) return String(n === 0 ? 12 : n);
        return String(n);
    }

    function _at(x, y) {
        const dx = x - width / 2, dy = y - height / 2;
        const radius = Math.hypot(dx, dy);
        const raw = Math.round(Math.atan2(dx, -dy) * _divisions / (2 * Math.PI));
        const base = (raw % _divisions + _divisions) % _divisions;
        return (_count === 24 && radius < (_outer + _inner) / 2) ? (base + 12) : base;
    }

    function _commit(n, advance) {
        if (!state) return;
        if (_isHour) {
            if (_is24) state.hour = n % 24;
            else state.hour = (n % 12) + (state.isPm ? 12 : 0);
            if (advance) state.selection = TimePickerSelectionMode.Minute;
        } else {
            state.minute = n % 60;
        }
    }

    background: Rectangle {
        objectName: "timeDialFace"
        radius: width / 2
        color: root.colors.clockDialColor
    }

    contentItem: Item {
        Item {
            id: hand
            anchors.centerIn: parent
            property real length: root._ring(root._indicated)
            rotation: (root._indicated % root._divisions) * 360 / root._divisions
            Behavior on rotation {
                enabled: !dialMouse.pressed
                RotationAnimation {
                    direction: RotationAnimation.Shortest
                    duration: Appearance.fastSpatial.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Appearance.fastSpatial.curve
                }
            }
            Behavior on length {
                enabled: !dialMouse.pressed
                NumberAnimation {
                    duration: Appearance.fastSpatial.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Appearance.fastSpatial.curve
                }
            }

            Rectangle {
                objectName: "timeDialTrack"
                width: root._spec.track
                height: hand.length
                x: -width / 2
                y: -height
                color: root.colors.selectorColor
                antialiasing: true
            }
            Rectangle {
                anchors.centerIn: parent
                width: root._spec.center
                height: width
                radius: width / 2
                color: root.colors.selectorColor
            }
            Rectangle {
                objectName: "timeDialHandle"
                width: root._spec.handle
                height: width
                radius: width / 2
                x: -width / 2
                y: -hand.length - radius
                color: root.colors.selectorColor
                Rectangle {
                    anchors.centerIn: parent
                    visible: !root._isHour && (root._indicated % 5 !== 0)
                    width: root._spec.center
                    height: width
                    radius: width / 2
                    color: root.colors.clockDialSelectedContentColor
                }
            }
        }

        Repeater {
            model: root._isHour ? root._count : 12
            delegate: Text {
                required property int index
                readonly property int n: root._isHour ? index : index * 5
                readonly property real ang: root._angle(n)
                readonly property real rad: root._ring(n)
                width: root._spec.handle
                height: width
                x: (root.width - width) / 2 + Math.sin(ang) * rad
                y: (root.height - height) / 2 - Math.cos(ang) * rad
                text: root._labelText(n)
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.family: Typography.bodyLarge.family
                font.pixelSize: Typography.bodyLarge.pixelSize
                readonly property real handRad: hand.rotation * Math.PI / 180
                readonly property real dist: Math.hypot(
                    Math.sin(ang) * rad - Math.sin(handRad) * hand.length,
                    Math.cos(ang) * rad - Math.cos(handRad) * hand.length
                )
                color: dist < root._spec.handle / 2
                    ? root.colors.clockDialSelectedContentColor
                    : root.colors.clockDialUnselectedContentColor
            }
        }

        MouseArea {
            id: dialMouse
            anchors.fill: parent
            property point origin: Qt.point(0, 0)
            property bool dragging: false
            function snapVal(x, y) {
                const n = root._at(x, y);
                return (root._isHour || dragging) ? n : ((Math.round(n / 5) * 5) % 60);
            }
            onPressed: mouse => {
                const r = Math.hypot(mouse.x - width / 2, mouse.y - height / 2);
                if (r > width / 2) { mouse.accepted = false; return; }
                origin = Qt.point(mouse.x, mouse.y);
                dragging = false;
                root._preview = snapVal(mouse.x, mouse.y);
            }
            onPositionChanged: mouse => {
                if (!pressed) return;
                if (Math.hypot(mouse.x - origin.x, mouse.y - origin.y) > Qt.styleHints.startDragDistance)
                    dragging = true;
                root._preview = snapVal(mouse.x, mouse.y);
            }
            onReleased: {
                if (root._preview >= 0) root._commit(root._preview, true);
                root._preview = -1;
            }
            onCanceled: root._preview = -1
        }
    }
}
