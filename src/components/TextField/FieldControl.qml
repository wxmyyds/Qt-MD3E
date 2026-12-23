pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

FocusScope {
    id: root
    required property QtObject state
    property bool readOnly: false
    property font textStyle: _font(_spec.inputStyle)
    property var labelPosition: TextFieldLabelPosition.inside()
    property Component label
    property Component placeholder
    property Component leadingIcon
    property Component trailingIcon
    property Component prefix
    property Component suffix
    property Component supportingText
    property bool isError: false
    property int keyboardOptions: Qt.ImhNone
    signal keyboardAction()
    property var lineLimits: TextFieldLineLimits.Default
    property real shape: _spec.radius
    property TextFieldColors colors: TextFieldColors { _outlined: root._outlined }
    property var contentPadding: _inside ? TextFieldDefaults.contentPaddingWithLabel()
                                        : TextFieldDefaults.contentPaddingWithoutLabel()
    property QtObject interactionSource: null

    property bool _outlined
    readonly property QtObject _spec: Appearance.textField
    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property bool _inside: !!label && !labelPosition.above
    readonly property bool _single: lineLimits === TextFieldLineLimits.SingleLine
    readonly property var _editor: editorHost.item?.editor ?? null
    readonly property bool _focused: enabled && !!_editor?.activeFocus
    readonly property bool _empty: !_editor?.length && !_editor?.preeditText.length
    readonly property bool _raised: !_inside || labelPosition.isAlwaysMinimized || _focused || !_empty || isError
    readonly property string _phase: !enabled ? "disabled" : isError ? "error" : _focused ? "focused" : "unfocused"
    readonly property string _name: Accessible.name || caption.item?.text || hint.item?.text || ""
    readonly property string _description: Accessible.description || helper.item?.text || ""
    readonly property real _start: contentPadding.start + (leadingIcon ? _spec.iconSize + _spec.iconGap : 0)
    readonly property real _end: contentPadding.end + (trailingIcon ? _spec.iconSize + _spec.iconGap : 0)
    readonly property real _available: Math.max(0, width - _start - _end)
    readonly property real _labelHeight: _inside ? _spec.labelLineHeight : 0
    readonly property real _line: Math.max(_spec.inputLineHeight, metrics.height)
    readonly property real _lines: _single ? 1 : Math.max(lineLimits.minHeightInLines ?? 1,
        Math.min(lineLimits.maxHeightInLines ?? Infinity, _editor?.lineCount ?? 1))
    // TextArea uses native line spacing, including fallback fonts. Only pad the
    // outside of the text block, never accumulate the first line's padding.
    readonly property real _spacing: _single ? _line : _editor?.lineCount
        ? _editor.contentHeight / _editor.lineCount : metrics.lineSpacing
    readonly property real _viewportHeight: _lines * _spacing
    readonly property real _inputHeight: _viewportHeight + Math.max(0, _line - _spacing)
    readonly property real _inputTop: contentPadding.top + _labelHeight
    readonly property real _before: prefix ? before.width + _spec.affixGap : 0
    readonly property real _after: suffix ? after.width + _spec.affixGap : 0
    readonly property font _small: _font(_spec.labelStyle)
    property color _ink: _color("Text")
    // Reveal the input row only as the floating label clears the text area.
    readonly property real _rowOpacity: !_inside ? 1 : Math.max(0, Math.min(1,
        1 - (caption.y + caption.height * caption.scale - _inputTop) / Math.max(1, _inputTop - contentPadding.top) * 2))
    property real _affixOpacity: _raised ? 1 : 0
    Behavior on _affixOpacity {
        enabled: root._ready
        NumberAnimation {
            duration: root._spec.effectsMotion.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root._spec.effectsMotion.curve
        }
    }
    property bool _ready: false
    Component.onCompleted: {
        editorHost.loadEditor();
        _ready = true;
    }
    on_SingleChanged: if (_ready) editorHost.loadEditor()
    implicitWidth: _spec.minWidth
    implicitHeight: box.y + box.height + (supportingText ? _spec.supportingGap + helper.height : 0)
    Accessible.ignored: true
    LayoutMirroring.childrenInherit: true

    function _font(style) {
        return Qt.font({family: style.family, pixelSize: style.pixelSize, weight: style.weight,
                        letterSpacing: style.letterSpacing});
    }
    function _color(role) { return colors[_phase + role + "Color"]; }
    function _x(start, size) { return _rtl ? width - start - size : start; }
    function _announce() {
        if (visible && enabled && isError && _description)
            helper.Accessible.announce(_description, Accessible.Assertive);
    }
    onIsErrorChanged: if (_ready && isError) Qt.callLater(_announce)
    on_DescriptionChanged: if (_ready && isError) Qt.callLater(_announce)
    FontMetrics { id: metrics; font: root.textStyle }
    Binding {
        target: root.interactionSource; when: !!target
        property: "focused"; value: root._focused
    }
    Binding {
        target: root.interactionSource; when: !!target
        property: "pressed"; value: root.enabled && pressObserver.active
    }
    Binding {
        target: root.interactionSource; when: !!target
        property: "hovered"; value: root.enabled && hover.hovered
    }
    component Tint: ColorAnimation {
        duration: root._spec.effectsMotion.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: root._spec.effectsMotion.curve
    }
    Behavior on _ink { enabled: root._ready; Tint {} }
    component Slot: Loader {
        required property string role
        property color contentColor: root._color(role)
        property font style: root.textStyle
        property bool multiline: false
        Behavior on contentColor { enabled: root._ready; Tint {} }
        onLoaded: {
            if (!(item instanceof Text)) return;
            item.Accessible.ignored = true;
            item.color = Qt.binding(() => contentColor);
            item.font = Qt.binding(() => style);
            item.verticalAlignment = Text.AlignVCenter;
            item.horizontalAlignment = Text.AlignLeft;
            item.wrapMode = multiline ? Text.Wrap : Text.NoWrap;
        }
    }
    component IconSlot: Loader {
        required property string role
        property color contentColor: root._color(role)
        Behavior on contentColor { enabled: root._ready; Tint {} }
        width: root._spec.actionSize; height: width
        y: (box.height - height) / 2
        onLoaded: {
            if (item instanceof T.AbstractButton) return;
            if ("iconSize" in item) item.iconSize = Qt.binding(() => root._spec.iconSize);
            if ("color" in item) item.color = Qt.binding(() => contentColor);
            if (!item.Accessible.name) item.Accessible.ignored = true;
        }
    }
    component Caret: Rectangle {
        objectName: "fieldCaret"
        width: root._spec.cursorWidth
        color: root.isError ? root.colors.errorCursorColor : root.colors.cursorColor
        visible: root._focused && !root.readOnly && root._editor.cursorVisible
        Behavior on color { Tint {} }
    }
    Item {
        id: box
        objectName: "fieldBox"
        y: root.label && root.labelPosition.above ? root._spec.labelLineHeight + root._spec.supportingGap : 0
        width: root.width
        height: Math.max(root._spec.minHeight, root._inputTop + root._inputHeight + root.contentPadding.bottom)
        Rectangle {
            objectName: "fieldContainer"
            anchors.fill: parent
            radius: root.shape
            color: root._color("Container")
            Behavior on color { enabled: root._ready; Tint {} }
        }
        StateLayer {
            objectName: "fieldState"
            anchors.fill: parent
            layerRadius: root.shape
            color: root.isError ? root._spec.errorStateLayerColor : root._spec.stateLayerColor
            hovered: hover.hovered && !root._focused
        }
        Rectangle {
            objectName: "fieldOutline"
            anchors.fill: parent
            radius: root.shape
            color: "transparent"
            border.width: root._spec.outlineWidth
            border.color: root._color("Indicator")
            Behavior on border.color { enabled: root._ready; Tint {} }
        }
        HoverHandler { id: hover; cursorShape: Qt.IBeamCursor }
        IconSlot {
            id: leading
            role: "LeadingIcon"
            sourceComponent: root.leadingIcon
            x: root._x(root.contentPadding.start + (root._spec.iconSize - width) / 2, width)
        }
        Slot {
            id: caption
            objectName: "fieldLabel"
            role: "Label"
            sourceComponent: root.label
            property real progress: root._raised ? 1 : 0
            readonly property real labelMinimizedProgress: Math.max(0, Math.min(1, progress))
            Behavior on progress {
                enabled: root._ready && root._inside
                NumberAnimation {
                    duration: root._spec.spatialMotion.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: root._spec.spatialMotion.curve
                }
            }
            readonly property bool above: root.labelPosition.above
            readonly property real available: above ? Math.max(0, root.width - 2 * root._spec.supportingPadding) : root._available
            readonly property real origin: above ? root._spec.supportingPadding : root._start
            function offset(alignment) {
                return (available - width * scale) * (alignment === Qt.AlignRight ? 1 : alignment === Qt.AlignHCenter ? 0.5 : 0);
            }
            x: root._x(origin + offset(root.labelPosition.expandedAlignment) * (1 - progress)
                       + offset(root.labelPosition.minimizedAlignment) * progress, width * scale)
            y: above ? -box.y : root.contentPadding.top + (1 - progress) * root._labelHeight / 2
                + (root._line * (1 - progress) + root._labelHeight * progress - height * scale) / 2
            transformOrigin: Item.TopLeft
            function interpolate(start, end) { return start + (end - start) * labelMinimizedProgress; }
            readonly property real size: interpolate(root.textStyle.pixelSize, root._small.pixelSize)
            // Compensate for integer font sizes only between animation endpoints.
            scale: size / style.pixelSize
            style: Qt.font({family: labelMinimizedProgress === 1 ? root._small.family : root.textStyle.family,
                pixelSize: Math.round(size), weight: Math.round(interpolate(root.textStyle.weight, root._small.weight)),
                letterSpacing: interpolate(root.textStyle.letterSpacing, root._small.letterSpacing)})
            height: interpolate(root._line, root._spec.labelLineHeight)
        }
        Slot {
            id: before
            role: "Prefix"
            sourceComponent: root.prefix
            x: root._x(root._start, width)
            y: root._inputTop; height: root._line
            opacity: root._affixOpacity * root._rowOpacity
        }
        Loader {
            id: editorHost
            opacity: root._rowOpacity
            focus: true
            clip: true
            width: Math.max(0, root._available - root._before - root._after)
            height: root._viewportHeight
            x: root._x(root._start + root._before, width)
            y: root._inputTop + (root._inputHeight - height) / 2
            function loadEditor() {
                const previous = root._editor;
                const position = previous?.cursorPosition ?? -1;
                const focused = previous?.activeFocus;
                const reason = previous?.focusReason;
                sourceComponent = root._single ? single : multi;
                if (position >= 0)
                    item.editor.cursorPosition = Math.min(position, item.editor.length);
                if (focused)
                    item.editor.focusReason = reason;
            }
        }
        Slot {
            id: hint
            objectName: "fieldHint"
            role: "Placeholder"
            sourceComponent: root.placeholder
            x: editorHost.x; y: root._inputTop
            width: editorHost.width; height: root._line
            clip: true
            property real reveal: root._raised ? 1 : 0
            opacity: root._empty ? reveal * root._rowOpacity : 0
            Behavior on reveal {
                enabled: root._ready
                NumberAnimation {
                    readonly property QtObject motion: root._raised ? root._spec.placeholderMotion : root._spec.effectsMotion
                    duration: motion.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: motion.curve
                }
            }
        }
        Slot {
            id: after
            role: "Suffix"
            sourceComponent: root.suffix
            x: root._x(root.width - root._end - width, width)
            y: root._inputTop; height: root._line
            opacity: root._affixOpacity * root._rowOpacity
        }
        IconSlot {
            id: trailing
            role: "TrailingIcon"
            sourceComponent: root.trailingIcon
            x: root._x(root.width - root.contentPadding.end - (root._spec.iconSize + width) / 2, width)
        }
        // Observe presses before the editor accepts them, without taking its grab.
        Item {
            anchors.fill: parent
            PointHandler {
                id: pressObserver
                onActiveChanged: {
                    if (!active || !root._editor) return;
                    const pos = point.position;
                    if ((leading.item instanceof T.AbstractButton && leading.contains(leading.mapFromItem(box, pos)))
                        || (trailing.item instanceof T.AbstractButton && trailing.contains(trailing.mapFromItem(box, pos)))) return;
                    root._editor.forceActiveFocus(Qt.MouseFocusReason);
                    root._editor.focusReason = Qt.MouseFocusReason;
                }
            }
        }
        Rectangle {
            objectName: "fieldFocus"
            anchors.fill: parent
            anchors.margins: root._spec.focusInset
            color: "transparent"
            radius: Math.max(0, root.shape - root._spec.focusInset)
            border.width: root._spec.focusThickness
            border.color: root._spec.focusColor
            visible: root._focused && [Qt.TabFocusReason, Qt.BacktabFocusReason, Qt.ShortcutFocusReason].includes(root._editor.focusReason)
        }
    }
    Slot {
        id: helper
        role: "SupportingText"
        objectName: "fieldHelper"
        sourceComponent: root.supportingText
        style: root._small
        multiline: true
        x: root._spec.supportingPadding
        y: box.y + box.height + root._spec.supportingGap
        width: Math.max(0, root.width - 2 * x)
        height: Math.max(root._spec.labelLineHeight, item?.implicitHeight ?? 0)
        Accessible.ignored: !root.isError || !root.supportingText
        Accessible.role: Accessible.AlertMessage
        Accessible.name: root._description
    }
    Component {
        id: single
        T.TextField {
            readonly property Item editor: this
            objectName: "fieldEditor"
            focus: true; activeFocusOnTab: true
            font: root.textStyle
            color: root._ink
            readOnly: root.readOnly
            inputMethodHints: root.keyboardOptions
            selectByMouse: true
            selectionColor: root.colors.textSelectionColors.backgroundColor
            selectedTextColor: root._spec.selectedTextColor
            cursorDelegate: Caret {}
            verticalAlignment: TextInput.AlignVCenter
            LayoutMirroring.enabled: false
            horizontalAlignment: root._rtl ? TextInput.AlignRight : TextInput.AlignLeft
            rightPadding: root._spec.cursorWidth
            text: root.state.text
            onTextEdited: root.state.text = text
            onAccepted: root.keyboardAction()
            Accessible.name: root._name
            Accessible.description: root._description
        }
    }
    Component {
        id: multi
        Flickable {
            objectName: "fieldViewport"
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            readonly property Item editor: area
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick
            // TextArea follows cursor changes, but not a resize with a stationary cursor.
            onHeightChanged: Qt.callLater(revealCursor)
            function revealCursor() {
                if (!area.activeFocus || height <= 0) return;
                const rect = area.cursorRectangle;
                if (rect.y < contentY)
                    contentY = rect.y;
                else if (rect.y + rect.height > contentY + height)
                    contentY = rect.y + rect.height - height;
            }
            T.TextArea.flickable: T.TextArea {
                id: area
                objectName: "fieldEditor"
                focus: true; activeFocusOnTab: true
                font: root.textStyle
                color: root._ink
                readOnly: root.readOnly
                inputMethodHints: root.keyboardOptions
                selectByMouse: true
                selectionColor: root.colors.textSelectionColors.backgroundColor
                selectedTextColor: root._spec.selectedTextColor
                cursorDelegate: Caret {}
                wrapMode: TextEdit.Wrap
                textFormat: TextEdit.PlainText
                Keys.onPressed: event => {
                    if (inputMethodComposing || (event.key !== Qt.Key_Tab && event.key !== Qt.Key_Backtab)) return;
                    const forward = event.key === Qt.Key_Tab && !(event.modifiers & Qt.ShiftModifier);
                    nextItemInFocusChain(forward).forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason);
                    event.accepted = true;
                }
                implicitWidth: contentWidth + leftPadding + rightPadding
                implicitHeight: contentHeight + topPadding + bottomPadding
                rightPadding: root._spec.cursorWidth
                horizontalAlignment: root._rtl ? TextEdit.AlignRight : TextEdit.AlignLeft
                text: root.state.text
                // TextEdit.textEdited is not available until Qt 6.9.
                onTextChanged: if (root._editor === area && root.state.text !== text) root.state.text = text
                Accessible.name: root._name
                Accessible.description: root._description
            }
        }
    }
}
