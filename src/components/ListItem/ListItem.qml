import QtQuick
import QtQuick.Templates as T
import MD3E.Theme
import MD3E.Icons
import MD3E.Color

FocusScope {
    id: row
    required property int index
    required property string text
    property string overline: ""
    property string supportingText: ""
    property string trailingText: ""
    property string iconName: ""
    property string trailingIconName: ""
    property string avatarText: ""
    property Component leading: null
    property Component content: null
    property Component trailing: null
    property Component expandedContent: null
    property var actions: []
    property bool dragged: false
    property color containerColor: selected ? spec.selectedColor : spec.containerColor
    property color contentColor: selected ? spec.selectedContentColor : spec.labelColor
    property color supportingColor: selected ? spec.selectedContentColor : spec.supportingColor
    property color stateLayerColor: Theme.colors.onSurface
    property color focusIndicatorColor: Theme.colors.secondary
    property color shadowColor: Theme.colors.shadow

    readonly property var view: ListView.view
    readonly property QtObject spec: Appearance.list
    readonly property bool selected: !!view && view.selectable && view.selectedIndexes.includes(index)
    readonly property bool expandable: !!expandedContent
    readonly property bool expanded: expandable && !!view && view.expandedIndexes.includes(index)
    readonly property bool multiple: !!view && view.selectionMode === "multiSelect"
    readonly property int actionCount: Array.isArray(actions) ? actions.length : 0
    readonly property bool valid: !!view && view.valid && text.trim().length > 0
        && Number(!!leading) + Number(!!iconName) + Number(!!avatarText) <= 1
        && Number(!!trailing) + Number(!!trailingIconName) + Number(actionCount > 0)
            + Number(expandable) + Number(view.selectable) <= 1
        && (!expandable || view.selectionMode === "singleAction")
        && Array.isArray(actions) && (view.selectionMode === "multiAction" ? actionCount >= 1 && actionCount <= 3
            && actions.every(a => typeof a?.text === "string" && a.text.trim()
                && typeof a.iconName === "string" && a.iconName.trim()) : !actionCount)
    readonly property bool interactive: valid && enabled && !dragged && view.selectionMode !== "readOnly"
    readonly property bool visualFocus: primary.visualFocus && interactive
    readonly property bool hovered: primary.hovered && interactive
    readonly property bool pressed: primary.down && interactive
    readonly property bool rtl: LayoutMirroring.enabled
    readonly property bool segmented: !!view && view.variant === "segmented"
    readonly property bool rounded: selected || expanded || pressed || visualFocus || dragged
    readonly property real inner: rounded ? spec.outerRadius : hovered ? spec.hoverRadius : segmented ? spec.innerRadius : 0
    readonly property real topRadius: segmented && index === 0 ? spec.outerRadius : inner
    readonly property real bottomRadius: segmented && view && index === view.count - 1 ? spec.outerRadius : inner
    readonly property color ink: !enabled ? Theme.colors.onSurface : dragged ? Theme.colors.onTertiaryContainer : contentColor
    readonly property color detail: !enabled ? Theme.colors.onSurface : dragged ? Theme.colors.onTertiaryContainer : supportingColor
    readonly property real minimumHeight: content ? spec.oneLineHeight
        : (overline && supportingText) || subtitle.lineCount > 1 ? spec.threeLineHeight
        : overline || supportingText ? spec.twoLineHeight : spec.oneLineHeight
    readonly property real headerHeight: Math.ceil(Math.max(minimumHeight,
        Math.max(start.height, middle.height, meta.height, endSlot.height) + 2 * spec.verticalPadding,
        actionCount ? Appearance.iconButton.minimumTarget : 0))
    readonly property bool alignTop: headerHeight >= (spec.twoLineHeight + spec.threeLineHeight) / 2

    width: view ? view.width : 0
    implicitHeight: valid ? headerHeight + reveal.height : 0
    visible: valid
    z: dragged ? 3 : 1
    Accessible.ignored: true

    function focusAction(n) {
        const target = n ? buttons.itemAt(n - 1) : primary;
        target.forceActiveFocus(Qt.TabFocusReason);
        target.focusReason = Qt.TabFocusReason;
    }
    function moveAction(step) {
        if (!actionCount) return false;
        let current = 0;
        for (let i = 0; i < actionCount; ++i)
            if (buttons.itemAt(i).activeFocus) current = i + 1;
        const next = current + step;
        if (next < 0 || next > actionCount) return false;
        focusAction(next);
        return true;
    }
    function offset(top, h) {
        return alignTop ? top : Math.round((headerHeight - h) / 2);
    }
    Rectangle {
        id: surface
        objectName: "listSurface"
        anchors.fill: parent
        topLeftRadius: row.topRadius; topRightRadius: topLeftRadius
        bottomLeftRadius: row.bottomRadius; bottomRightRadius: bottomLeftRadius
        color: !row.enabled && row.selected ? ColorScheme.applyAlpha(Theme.colors.onSurface, row.spec.disabledOpacity)
            : row.dragged && row.enabled ? Theme.colors.tertiaryContainer : row.containerColor
        Behavior on topLeftRadius { ListMotion {} }
        Behavior on bottomLeftRadius { ListMotion {} }
        Behavior on color { ColorAnimation { duration: Appearance.durations.expressiveFastEffects } }
        Loader {
            anchors.fill: parent
            z: -1
            active: row.dragged && row.enabled
            sourceComponent: SurfaceShadow {
                targetElevation: row.spec.draggedElevation
                leftCorner: row.spec.outerRadius
                tint: row.shadowColor
            }
        }
    }
    T.Button {
        id: primary
        objectName: "listPrimary"
        width: Math.max(0, row.width - commands.width - (row.actionCount ? row.spec.horizontalPadding : 0))
        x: row.rtl ? row.width - width : 0
        height: row.headerHeight
        enabled: row.interactive
        Accessible.focusable: row.interactive
        focusPolicy: Qt.NoFocus
        hoverEnabled: true
        Accessible.role: row.multiple ? Accessible.CheckBox : row.view?.selectable ? Accessible.RadioButton
            : row.view?.selectionMode === "readOnly" ? Accessible.ListItem : Accessible.Button
        Accessible.name: [row.overline, row.text, row.supportingText, row.trailingText].filter(Boolean).join(", ")
        Accessible.checkable: !!row.view?.selectable
        Accessible.checked: row.selected
        Accessible.description: row.expandable ? (row.expanded ? qsTr("Expanded") : qsTr("Collapsed")) : ""
        z: 1
        PointHandler {
            target: null
            onActiveChanged: if (active) row.view.focusFromPointer(row.index, primary)
        }
        onClicked: row.view.activate(row)
        onDownChanged: {
            if (down) ripple.startAt(pressY, width - pressX);
            else ripple.finish();
        }
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                event.accepted = true;
                if (!event.isAutoRepeat) primary.click();
            }
        }
    }
    // Rotate the shared left/right feedback geometry onto the top/bottom edges.
    Item {
        width: primary.height; height: primary.width
        anchors.centerIn: primary
        rotation: 90
        StateLayer {
            anchors.fill: parent
            leftRadius: surface.topLeftRadius
            rightRadius: surface.bottomLeftRadius
            color: row.dragged ? Theme.colors.onTertiaryContainer : row.stateLayerColor
            visible: !ripple.active && row.enabled
            hovered: row.hovered; focused: row.visualFocus; dragged: row.dragged
        }
        RippleEffect {
            id: ripple
            anchors.fill: parent
            leftRadius: surface.topLeftRadius
            rightRadius: surface.bottomLeftRadius
            enabled: row.interactive
            color: row.stateLayerColor
        }
    }
    component Copy: Text {
        property QtObject typography: Typography.labelSmall
        visible: text.length > 0
        textFormat: Text.PlainText
        font.family: typography.family; font.pixelSize: typography.pixelSize
        font.weight: typography.weight; font.letterSpacing: typography.letterSpacing
        color: row.detail
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
        LayoutMirroring.enabled: row.rtl
        elide: Text.ElideRight
        maximumLineCount: 1
        lineHeightMode: Text.FixedHeight
        lineHeight: row.spec.captionHeight
        Accessible.ignored: true
    }
    component Glyph: MaterialSymbol {
        width: row.spec.iconSize; height: width; iconSize: width
        color: row.detail
        Accessible.ignored: true
    }
    Item {
        width: row.width; height: row.headerHeight
        opacity: row.enabled ? 1 : row.spec.disabledOpacity
        readonly property real padding: row.spec.horizontalPadding
        readonly property real gap: row.spec.gap
        readonly property real trailingSpace: commands.width || endSlot.width
        readonly property real occupied: padding * 2 + start.width + (start.width ? gap : 0)
            + trailingSpace + (trailingSpace ? gap : 0)
        Loader {
            id: start
            x: row.rtl ? row.width - parent.padding - width : parent.padding
            y: row.offset(row.spec.verticalPadding, height)
            sourceComponent: row.leading || (row.avatarText ? avatar : row.iconName ? icon : null)
            Component { id: icon; Glyph { text: row.iconName } }
            Component {
                id: avatar
                Rectangle {
                    implicitWidth: row.spec.avatarSize; implicitHeight: implicitWidth; radius: width / 2
                    color: Theme.colors.primaryContainer
                    Copy {
                        anchors.centerIn: parent
                        width: parent.width
                        text: row.avatarText; typography: Typography.titleMedium
                        color: Theme.colors.onPrimaryContainer
                        horizontalAlignment: Text.AlignHCenter
                        lineHeight: row.spec.labelHeight
                    }
                }
            }
        }
        Item {
            id: middle
            width: Math.max(0, parent.width - parent.occupied - (meta.visible ? meta.width + parent.gap : 0))
            height: row.content ? custom.height : labels.implicitHeight
            x: row.rtl ? parent.width - parent.padding - start.width - (start.width ? parent.gap : 0) - width
                : parent.padding + start.width + (start.width ? parent.gap : 0)
            y: row.offset(row.spec.verticalPadding, height)
            clip: true
            Loader { id: custom; width: parent.width; sourceComponent: row.content }
            Column {
                id: labels
                visible: !row.content
                width: parent.width
                Copy { width: parent.width; text: row.overline }
                Copy {
                    id: label
                    objectName: "listLabel"
                    width: parent.width; text: row.text; color: row.ink
                    typography: Typography.bodyLarge; lineHeight: row.spec.labelHeight
                    maximumLineCount: 2; wrapMode: Text.Wrap
                }
                Copy {
                    id: subtitle
                    width: parent.width; text: row.supportingText
                    typography: Typography.bodyMedium; lineHeight: row.spec.supportingHeight
                    maximumLineCount: 3; wrapMode: Text.Wrap
                }
            }
        }
        Copy {
            id: meta
            text: row.trailingText
            width: Math.min(implicitWidth, Math.max(0, parent.width - parent.occupied) / 3)
            x: row.rtl ? middle.x - parent.gap - width : middle.x + middle.width + parent.gap
            y: row.offset(row.spec.verticalPadding, height)
        }
        Loader {
            id: endSlot
            x: row.rtl ? parent.padding : parent.width - parent.padding - width
            y: row.offset(row.spec.verticalPadding, height)
            sourceComponent: row.trailing || (row.multiple ? box : row.expandable || row.view?.selectable || row.trailingIconName ? symbol : null)
            Component {
                id: symbol
                Glyph {
                    text: row.expandable ? "expand_more" : row.view?.selectable ? (row.selected ? "check" : "") : row.trailingIconName
                    rotation: row.expanded ? 180 : 0
                    Behavior on rotation { ListMotion {} }
                }
            }
            Component {
                id: box
                Item {
                    implicitWidth: row.spec.iconSize; implicitHeight: implicitWidth
                    CheckBox {
                        anchors.centerIn: parent
                        hoverEnabled: false
                        checked: row.selected
                        Accessible.name: row.text
                        Accessible.ignored: true
                        focusPolicy: Qt.NoFocus
                    }
                }
            }
        }
    }
    Row {
        id: commands
        x: row.rtl ? row.spec.horizontalPadding : row.width - row.spec.horizontalPadding - width
        layoutDirection: row.rtl ? Qt.RightToLeft : Qt.LeftToRight
        LayoutMirroring.enabled: false
        Repeater {
            id: buttons
            model: row.valid ? row.actions : []
            IconButton {
                id: command
                height: row.headerHeight
                objectName: "listAction" + index
                required property int index
                required property var modelData
                text: modelData.text
                iconName: modelData.iconName
                iconSize: row.spec.iconSize
                variant: "standard"
                contentColor: row.detail
                enabled: row.interactive
                focusPolicy: Qt.NoFocus
                PointHandler {
                    target: null
                    onActiveChanged: if (active) row.view.focusFromPointer(row.index, command)
                }
                onClicked: row.view.actionTriggered(row.index, index)
            }
        }
    }
    Item {
        id: reveal
        y: row.headerHeight; width: row.width
        height: Math.max(0, progress * expansion.height)
        property real progress: row.expanded ? 1 : 0
        Behavior on progress { ListMotion {} }
        clip: true
        enabled: row.expanded
        Loader {
            id: expansion
            active: row.expanded || reveal.progress > 0
            width: parent.width
            sourceComponent: row.expandedContent
        }
    }
    Rectangle {
        objectName: "listFocus"
        visible: row.visualFocus
        x: primary.x; width: primary.width; height: primary.height
        topLeftRadius: surface.topLeftRadius; topRightRadius: topLeftRadius
        bottomLeftRadius: surface.bottomLeftRadius; bottomRightRadius: bottomLeftRadius
        color: "transparent"
        border.color: row.focusIndicatorColor; border.width: row.spec.focusThickness
    }
    Divider {
        visible: !!row.view && row.view.dividers && row.index < row.view.count - 1
        anchors.bottom: parent.bottom; width: parent.width
        startInset: row.spec.horizontalPadding; endInset: startInset
    }
}
