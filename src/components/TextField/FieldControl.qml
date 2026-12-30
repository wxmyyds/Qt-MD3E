pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

FocusScope {
    id: root
    required property QtObject state
    property bool readOnly: false
    property font textStyle: _font(_spec.inputStyle)
    property var labelPosition: _outlined ? TextFieldLabelPosition.cutout() : TextFieldLabelPosition.inside()
    property Component label: null
    property Component placeholder: null
    property Component leadingIcon: null
    property Component trailingIcon: null
    property Component prefix: null
    property Component suffix: null
    property Component supportingText: null
    property bool isError: false
    property int keyboardOptions: Qt.ImhNone
    signal keyboardAction()
    property var lineLimits: TextFieldLineLimits.Default
    property var shape: _outlined ? OutlinedTextFieldDefaults.shape : TextFieldDefaults.shape
    property TextFieldColors colors: _outlined ? OutlinedTextFieldDefaults.colors() : TextFieldDefaults.colors()
    property var contentPadding: _inside ? TextFieldDefaults.contentPaddingWithLabel()
                                        : TextFieldDefaults.contentPaddingWithoutLabel()
    property QtObject interactionSource: null

    property bool _outlined: false
    readonly property QtObject _spec: Appearance.textField
    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property bool _above: !!label && !!labelPosition.above
    readonly property bool _cutout: !!label && !!labelPosition.cutout
    readonly property bool _inside: !!label && !_above && !_cutout
    readonly property bool _floating: _inside || _cutout
    readonly property bool _single: lineLimits === TextFieldLineLimits.SingleLine
    readonly property var _editor: editorHost.item?.editor ?? null
    readonly property bool _focused: enabled && !!_editor?.activeFocus
    readonly property bool _empty: !_editor?.length && !_editor?.preeditText.length
    readonly property bool _raised: !_floating || !!labelPosition.isAlwaysMinimized || _focused || !_empty
    readonly property string _phase: !enabled ? "disabled" : isError ? "error" : _focused ? "focused" : "unfocused"
    readonly property string _name: Accessible.name || caption.item?.text || hint.item?.text || ""
    readonly property string _description: Accessible.description || helper.item?.text || ""

    // With leading/trailing icon: 12dp outer pad + 24dp icon + 16dp gap = 52dp text offset
    readonly property real _start: leadingIcon
        ? (_spec.iconEdgePadding + _spec.iconSize + _spec.iconGap)
        : contentPadding.start
    readonly property real _end: trailingIcon
        ? (_spec.iconEdgePadding + _spec.iconSize + _spec.iconGap)
        : contentPadding.end
    readonly property real _available: Math.max(0, width - _start - _end)

    readonly property real _labelHeight: _inside ? _spec.labelLineHeight : 0
    readonly property real _cutoutTopOffset: _cutout ? Math.round(_spec.labelLineHeight / 2) : 0
    readonly property real _line: Math.max(_spec.inputLineHeight, metrics.height)
    readonly property real _lines: _single ? 1 : Math.max(lineLimits.minHeightInLines ?? 1,
        Math.min(lineLimits.maxHeightInLines ?? Infinity, _editor?.lineCount ?? 1))
    readonly property real _spacing: _single ? _line : _editor?.lineCount
        ? _editor.contentHeight / _editor.lineCount : metrics.lineSpacing
    readonly property real _viewportHeight: _lines * _spacing
    readonly property real _inputHeight: _viewportHeight + Math.max(0, _line - _spacing)
    readonly property real _inputTop: _inside
        ? (contentPadding.top + _labelHeight)
        : (_cutout ? _spec.inputPadding : contentPadding.top)
    readonly property real _before: prefix ? before.width + _spec.affixGap : 0
    readonly property real _after: suffix ? after.width + _spec.affixGap : 0
    readonly property font _small: _font(_spec.labelStyle)
    property color _ink: _color("Text")

    readonly property real _rowOpacity: !_floating ? 1 : Math.max(0, Math.min(1, caption.labelMinimizedProgress * 2 - 0.5))
    property real _affixOpacity: _raised ? 1 : 0
    Behavior on _affixOpacity {
        enabled: root._ready
        NumberAnimation {
            duration: root._spec.effectsMotion.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root._spec.effectsMotion.curve
        }
    }

    property real _strokeThickness: (_focused || (isError && _focused))
        ? _spec.focusedOutlineWidth : _spec.outlineWidth
    Behavior on _strokeThickness {
        enabled: root._ready
        NumberAnimation {
            duration: root._spec.spatialMotion.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root._spec.spatialMotion.curve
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
        return Qt.font({
            family: style.family,
            pixelSize: style.pixelSize,
            weight: style.weight,
            letterSpacing: style.letterSpacing
        });
    }
    function _color(role) { return colors[_phase + role + "Color"]; }
    function _x(start, size) { return _rtl ? width - start - size : start; }
    function _corner(spec, key, fallbackKey) {
        const limit = Math.min(box.width, box.height) / 2;
        if (typeof spec === "number") return Math.max(0, Math.min(spec, limit));
        if (spec && typeof spec === "object") {
            let v = spec[key];
            if (v === undefined && fallbackKey) v = spec[fallbackKey];
            return Math.max(0, Math.min(v ?? 0, limit));
        }
        return 0;
    }
    function _announce() {
        if (visible && enabled && isError && _description)
            helper.Accessible.announce(_description, Accessible.Assertive);
    }
    onIsErrorChanged: if (_ready && isError) Qt.callLater(_announce)
    on_DescriptionChanged: if (_ready && isError) Qt.callLater(_announce)
    FontMetrics { id: metrics; font: root.textStyle }

    Binding { target: root.interactionSource; property: "focused"; value: root._focused }
    Binding { target: root.interactionSource; property: "pressed"; value: root.enabled && pressObserver.active }
    Binding { target: root.interactionSource; property: "hovered"; value: root.enabled && hover.hovered }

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
        width: root._spec.actionSize
        height: width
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

    component FieldContainer: Rectangle {
        objectName: "fieldContainer"
        topLeftRadius: box.rTL
        topRightRadius: box.rTR
        bottomRightRadius: box.rBR
        bottomLeftRadius: box.rBL
        color: root._color("Container")
        Behavior on color { enabled: root._ready; Tint {} }
    }

    Component {
        id: filledContainer
        FieldContainer {
            StateLayer {
                objectName: "fieldState"
                anchors.fill: parent
                topLeftRadius: box.rTL
                topRightRadius: box.rTR
                bottomRightRadius: box.rBR
                bottomLeftRadius: box.rBL
                color: root.isError ? root._spec.errorStateLayerColor : root._spec.stateLayerColor
                hovered: hover.hovered && !root._focused
            }

            // Filled bottom active indicator line (1dp unfocused / 2dp focused)
            Rectangle {
                objectName: "fieldIndicator"
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: root._strokeThickness
                readonly property color _hoveredIndicatorColor: {
                    const base = root.colors[root._phase + "IndicatorColor"];
                    if (root.enabled && !root._focused && !root.isError && hover.hovered
                            && !Qt.colorEqual(base, "transparent"))
                        return root._spec.hoverOutlineColor;
                    return base;
                }
                color: _hoveredIndicatorColor
                Behavior on color { enabled: root._ready; Tint {} }
            }
        }
    }

    Component {
        id: outlinedContainer
        FieldContainer {
            // Outlined border with top-edge label cutout
            Canvas {
                id: outlineCanvas
                objectName: "fieldOutline"
                anchors.fill: parent
                antialiasing: true

                property color strokeColor: {
                    const base = root.colors[root._phase + "IndicatorColor"];
                    if (root.enabled && !root._focused && hover.hovered)
                        return root.isError ? root._spec.errorHoverOutlineColor : root._spec.hoverOutlineColor;
                    return base;
                }
                Behavior on strokeColor { enabled: root._ready; Tint {} }

                readonly property real cutProgress: root._cutout ? caption.labelMinimizedProgress : 0
                readonly property real labelW: caption.width * caption.scale
                readonly property real cutStart: cutProgress > 0.01 && labelW > 0
                    ? Math.max(box.rTL, caption.x - root._spec.cutoutPadding) : 0
                readonly property real cutEnd: cutProgress > 0.01 && labelW > 0
                    ? Math.min(width - box.rTR, caption.x + labelW + root._spec.cutoutPadding) : 0

                onStrokeColorChanged: requestPaint()
                onCutProgressChanged: requestPaint()
                onCutStartChanged: requestPaint()
                onCutEndChanged: requestPaint()
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                Connections {
                    target: root
                    function on_StrokeThicknessChanged() { outlineCanvas.requestPaint(); }
                    function onShapeChanged() { outlineCanvas.requestPaint(); }
                }

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    ctx.clearRect(0, 0, width, height);
                    const sw = root._strokeThickness;
                    if (sw <= 0 || width <= sw || height <= sw) return;
                    const half = sw / 2;
                    const x0 = half, y0 = half, x1 = width - half, y1 = height - half;
                    const tl = Math.max(0, box.rTL - half);
                    const tr = Math.max(0, box.rTR - half);
                    const br = Math.max(0, box.rBR - half);
                    const bl = Math.max(0, box.rBL - half);

                    ctx.strokeStyle = strokeColor;
                    ctx.lineWidth = sw;
                    ctx.lineCap = "butt";
                    ctx.beginPath();

                    const hasGap = cutProgress > 0.02 && cutEnd > cutStart;
                    const mid = (cutStart + cutEnd) / 2;
                    const gStart = mid - (mid - cutStart) * cutProgress;
                    const gEnd = mid + (cutEnd - mid) * cutProgress;

                    if (hasGap) {
                        ctx.moveTo(Math.max(x0 + tl, gEnd), y0);
                    } else {
                        ctx.moveTo(x0 + tl, y0);
                    }
                    ctx.lineTo(x1 - tr, y0);
                    if (tr > 0) ctx.arcTo(x1, y0, x1, y0 + tr, tr);
                    ctx.lineTo(x1, y1 - br);
                    if (br > 0) ctx.arcTo(x1, y1, x1 - br, y1, br);
                    ctx.lineTo(x0 + bl, y1);
                    if (bl > 0) ctx.arcTo(x0, y1, x0, y1 - bl, bl);
                    ctx.lineTo(x0, y0 + tl);
                    if (tl > 0) ctx.arcTo(x0, y0, x0 + tl, y0, tl);
                    if (hasGap) {
                        ctx.lineTo(Math.min(x1 - tr, gStart), y0);
                    } else {
                        ctx.closePath();
                    }
                    ctx.stroke();
                }
            }
        }
    }

    Item {
        id: box
        objectName: "fieldBox"
        y: root._above ? (root._spec.labelLineHeight + root._spec.aboveLabelBottomPadding) : root._cutoutTopOffset
        width: root.width
        height: Math.max(root._spec.minHeight, root._inputTop + root._inputHeight + (root._cutout ? root._spec.inputPadding : root.contentPadding.bottom))

        readonly property real rTL: root._corner(root.shape, root._rtl ? "topEnd" : "topStart", "topLeft")
        readonly property real rTR: root._corner(root.shape, root._rtl ? "topStart" : "topEnd", "topRight")
        readonly property real rBR: root._corner(root.shape, root._rtl ? "bottomStart" : "bottomEnd", "bottomRight")
        readonly property real rBL: root._corner(root.shape, root._rtl ? "bottomEnd" : "bottomStart", "bottomLeft")

        // A hidden Canvas can still paint, so create only the selected container.
        Loader {
            anchors.fill: parent
            sourceComponent: root._outlined ? outlinedContainer : filledContainer
        }

        HoverHandler { id: hover; cursorShape: Qt.IBeamCursor }

        IconSlot {
            id: leading
            role: "LeadingIcon"
            sourceComponent: root.leadingIcon
            x: root._x(root._spec.iconEdgePadding + (root._spec.iconSize - width) / 2, width)
        }

        Slot {
            id: caption
            objectName: "fieldLabel"
            role: "Label"
            sourceComponent: root.label
            property real progress: root._raised ? 1 : 0
            readonly property real labelMinimizedProgress: Math.max(0, Math.min(1, progress))
            Behavior on progress {
                enabled: root._ready && root._floating
                NumberAnimation {
                    duration: root._spec.spatialMotion.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: root._spec.spatialMotion.curve
                }
            }
            readonly property bool above: root._above
            readonly property bool cutout: root._cutout
            readonly property real minOrigin: above ? root._spec.aboveLabelHorizontalPadding
                : cutout ? root.contentPadding.start : root._start
            readonly property real expOrigin: above ? root._spec.aboveLabelHorizontalPadding : root._start
            readonly property real minAvail: above
                ? Math.max(0, root.width - 2 * root._spec.aboveLabelHorizontalPadding)
                : cutout ? Math.max(0, root.width - root.contentPadding.start - root.contentPadding.end)
                : root._available
            readonly property real expAvail: above ? minAvail : root._available

            function offset(alignment, avail) {
                return (avail - width * scale) * (alignment === Qt.AlignRight ? 1 : alignment === Qt.AlignHCenter ? 0.5 : 0);
            }

            readonly property real startPos: (expOrigin + offset(root.labelPosition.expandedAlignment, expAvail)) * (1 - labelMinimizedProgress)
                + (minOrigin + offset(root.labelPosition.minimizedAlignment, minAvail)) * labelMinimizedProgress

            x: root._x(startPos, width * scale)
            readonly property real expandedY: (box.height - height * scale) / 2
            readonly property real minimizedY: above ? -box.y
                : cutout ? (-height * scale / 2)
                : root.contentPadding.top
            y: expandedY * (1 - labelMinimizedProgress) + minimizedY * labelMinimizedProgress
            transformOrigin: Item.TopLeft

            function interpolate(start, end) { return start + (end - start) * labelMinimizedProgress; }
            readonly property real size: interpolate(root.textStyle.pixelSize, root._small.pixelSize)
            scale: size / style.pixelSize
            style: Qt.font({
                family: labelMinimizedProgress === 1 ? root._small.family : root.textStyle.family,
                pixelSize: Math.round(size),
                weight: Math.round(interpolate(root.textStyle.weight, root._small.weight)),
                letterSpacing: interpolate(root.textStyle.letterSpacing, root._small.letterSpacing)
            })
            height: interpolate(root._line, root._spec.labelLineHeight)
        }

        Slot {
            id: before
            role: "Prefix"
            sourceComponent: root.prefix
            x: root._x(root._start, width)
            y: root._inputTop
            height: root._line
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
            x: editorHost.x
            y: root._inputTop
            width: editorHost.width
            height: root._line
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
            y: root._inputTop
            height: root._line
            opacity: root._affixOpacity * root._rowOpacity
        }

        IconSlot {
            id: trailing
            role: "TrailingIcon"
            sourceComponent: root.trailingIcon
            x: root._x(root.width - root._spec.iconEdgePadding - (root._spec.iconSize + width) / 2, width)
        }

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
                onTextChanged: if (root._editor === area && root.state.text !== text) root.state.text = text
                Accessible.name: root._name
                Accessible.description: root._description
            }
        }
    }
}
