import QtQuick
import QtQuick.Templates as T
import MD3E.Theme
import MD3E.Color

QtObject {
    component Colors: QtObject {
        property color containerColor: Appearance.search.containerColor
    }
    component InputField: T.TextField {
        id: editor
        required property QtObject textFieldState
        required property SearchBarState searchBarState
        signal search(string query)
        property Component placeholder
        property Component leadingIcon
        property Component trailingIcon
        property Component prefix
        property Component suffix
        property QtObject interactionSource: null
        property real shape: _spec.barHeight / 2
        readonly property QtObject _spec: Appearance.search
        readonly property bool _keyboard: activeFocus && [Qt.TabFocusReason, Qt.BacktabFocusReason, Qt.ShortcutFocusReason].includes(focusReason)
        readonly property bool _expanded: searchBarState._present
        readonly property bool _rtl: LayoutMirroring.enabled
        readonly property real _start: leading.width + (leading.width ? 2 * _spec.actionPadding : _spec.textPadding)
        readonly property real _end: trailing.width + (trailing.width ? 2 * _spec.actionPadding : _spec.textPadding)
        property bool _pressed: false
        readonly property QtObject colors: QtObject {
            property color focusedTextColor: editor._spec.inputColor
            property color unfocusedTextColor: editor._spec.inputColor
            property color disabledTextColor: ColorScheme.applyAlpha(editor._spec.inputColor, editor._spec.disabledOpacity)
            property color cursorColor: editor._spec.cursorColor
            property color focusedPlaceholderColor: editor._spec.supportingColor
            property color unfocusedPlaceholderColor: editor._spec.supportingColor
            property color disabledPlaceholderColor: disabledTextColor
        }
        implicitWidth: _spec.minWidth
        implicitHeight: _spec.barHeight
        leftPadding: _rtl ? _end + after.width : _start + before.width
        rightPadding: _rtl ? _start + before.width : _end + after.width
        verticalAlignment: TextInput.AlignVCenter
        horizontalAlignment: TextInput.AlignLeft
        selectByMouse: true
        hoverEnabled: true
        activeFocusOnTab: true
        activeFocusOnPress: _expanded
        font.family: _spec.textStyle.family
        font.pixelSize: _spec.textStyle.pixelSize
        font.weight: _spec.textStyle.weight
        color: !enabled ? colors.disabledTextColor : activeFocus ? colors.focusedTextColor : colors.unfocusedTextColor
        placeholderTextColor: !enabled ? colors.disabledPlaceholderColor
            : activeFocus ? colors.focusedPlaceholderColor : colors.unfocusedPlaceholderColor
        selectionColor: _spec.selectionColor
        selectedTextColor: _spec.selectedTextColor
        cursorDelegate: Rectangle {
            width: 2
            color: editor.colors.cursorColor
            opacity: editor.enabled && editor.activeFocus && editor._expanded && !editor.readOnly ? 1 : 0
        }
        text: textFieldState.text
        onTextEdited: {
            textFieldState.text = text;
            if (!_expanded) searchBarState.animateToExpanded();
        }
        onPressed: event => {
            _pressed = true;
            if (!_expanded) ripple.startAt(event.x, event.y);
        }
        onReleased: event => {
            _pressed = false;
            ripple.finish();
            if (!_expanded && contains(Qt.point(event.x, event.y))) searchBarState.animateToExpanded();
        }
        onVisibleChanged: if (!visible) _pressed = false
        onAccepted: {
            search(text);
            if (searchBarState.targetValue === SearchBarState.Expanded) searchBarState._focusResults();
        }
        Keys.onPressed: event => {
            if (inputMethodComposing) return;
            if (!_expanded && [Qt.Key_Space, Qt.Key_Enter, Qt.Key_Return, Qt.Key_Down].includes(event.key)) {
                event.accepted = true;
                searchBarState.animateToExpanded();
            } else if (_expanded && event.key === Qt.Key_Down) {
                event.accepted = true;
                searchBarState._focusResults();
            }
        }
        Accessible.role: Accessible.EditableText
        Accessible.name: hint.item?.text ?? ""
        Accessible.onPressAction: if (enabled) searchBarState.animateToExpanded()
        Binding {
            target: editor.interactionSource; when: editor.interactionSource !== null && editor.visible
            property: "hovered"; value: editor.enabled && editor.hovered
        }
        Binding {
            target: editor.interactionSource; when: editor.interactionSource !== null && editor.visible
            property: "focused"; value: editor.enabled && editor.activeFocus
        }
        Binding {
            target: editor.interactionSource; when: editor.interactionSource !== null && editor.visible
            property: "pressed"; value: editor.enabled && editor._pressed
        }
        background: Item {
            StateLayer {
                anchors.fill: parent
                layerRadius: editor.shape
                color: editor._spec.inputColor
                hovered: editor.hovered && !editor._expanded
                visible: !ripple.active
            }
            RippleEffect {
                id: ripple
                anchors.fill: parent
                shapeRadius: editor.shape
                color: editor._spec.inputColor
            }
            Rectangle {
                objectName: "searchFocus"
                anchors.fill: parent
                anchors.margins: -editor._spec.focusOffset - border.width
                radius: editor.shape - anchors.margins
                color: "transparent"
                border.color: editor._spec.focusColor
                border.width: editor._spec.focusThickness
                visible: editor.enabled && editor._keyboard
            }
        }
        Loader {
            id: leading
            anchors.left: parent.left; anchors.leftMargin: editor._spec.actionPadding
            anchors.verticalCenter: parent.verticalCenter
            sourceComponent: editor.leadingIcon
            width: sourceComponent ? editor._spec.actionSize : 0
            height: editor._spec.actionSize
        }
        Loader {
            id: before
            anchors.left: parent.left; anchors.leftMargin: editor._start
            anchors.verticalCenter: parent.verticalCenter
            sourceComponent: editor.prefix
        }
        Loader {
            id: hint
            anchors.left: before.right; anchors.right: after.left
            anchors.verticalCenter: parent.verticalCenter
            sourceComponent: editor.placeholder
            visible: !editor.length && !editor.preeditText.length
            clip: true
            onLoaded: {
                item.Accessible.ignored = true;
                if (item instanceof Text) {
                    item.color = Qt.binding(() => editor.placeholderTextColor);
                    item.font = Qt.binding(() => editor.font);
                    item.elide = Text.ElideRight;
                }
            }
        }
        Loader {
            id: after
            anchors.right: parent.right; anchors.rightMargin: editor._end
            anchors.verticalCenter: parent.verticalCenter
            sourceComponent: editor.suffix
        }
        Loader {
            id: trailing
            anchors.right: parent.right; anchors.rightMargin: editor._spec.actionPadding
            anchors.verticalCenter: parent.verticalCenter
            sourceComponent: editor.trailingIcon
            width: sourceComponent ? editor._spec.actionSize : 0
            height: editor._spec.actionSize
        }
    }
}
