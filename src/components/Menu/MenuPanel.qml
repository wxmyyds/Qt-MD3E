import QtQuick
import MD3E.Color
import MD3E.Icons
import MD3E.Theme

Item {
    id: panel
    required property var session
    required property var entries
    required property var prefix
    required property Item ownerRow
    required property int depth
    readonly property var menu: session.menu
    readonly property QtObject style: Appearance.menu
    readonly property bool rtl: session.rtl
    readonly property bool scrolling: column.height > height
    readonly property bool active: session.panels.length === depth + 1
    // Reserve columns for the whole panel, independent of individual check states.
    readonly property real iconColumn: style.iconSize + style.spacing
    readonly property real checkColumn: menu.selectionMode === "action" ? 0 : iconColumn
    readonly property real labelStart: style.horizontalPadding + checkColumn
        + (entries.some(e => !!e.iconName) ? iconColumn : 0)
    readonly property real preferredWidth: {
        let widest = style.minimumWidth;
        for (let i = 0; i < rows.count; ++i) {
            const row = rows.itemAt(i);
            if (row)
                widest = Math.max(widest, Math.ceil(row.implicitWidth));
        }
        return widest;
    }
    readonly property real edge: style.edge
    readonly property real inset: style.padding
    readonly property real endX: Math.max(edge, session.width - edge - width)
    readonly property real endY: Math.max(edge, session.height - edge - height)
    readonly property point anchor: {
        if (ownerRow)
            return ownerRow.panelPosition;
        const source = session.anchor;
        if (!source || !parent)
            return Qt.point(0, 0);
        const point = session.point;
        return source.mapToItem(parent, point ? point.x : 0, point ? point.y : 0);
    }
    readonly property real anchorWidth: ownerRow ? ownerRow.width : session.point ? 0 : session.anchor?.width ?? 0
    readonly property real anchorHeight: ownerRow ? ownerRow.height : session.point ? 0 : session.anchor?.height ?? 0
    readonly property bool above: !ownerRow && anchor.y + anchorHeight + style.offset > endY
        && anchor.y > session.height - anchor.y - anchorHeight
    readonly property real rightX: anchor.x + anchorWidth + style.offset
    readonly property real leftX: anchor.x - width - style.offset
    readonly property bool onLeft: rtl ? leftX >= edge || rightX > endX : rightX > endX && leftX >= edge
    property real corner: !active ? style.inactiveRadius : depth ? style.activeRadius : style.radius
    Behavior on corner { NumberAnimation { duration: panel.style.motion.duration } }
    objectName: "menuPanel-" + depth
    Accessible.role: Accessible.PopupMenu
    Accessible.name: ownerRow ? ownerRow.entry.text : ""
    width: Math.max(0, Math.min(session.width - 2 * edge, style.maximumWidth, preferredWidth))
    height: Math.max(0, Math.min(session.height - 2 * edge, column.height))
    x: Math.round(Math.max(edge, Math.min(endX, ownerRow ? (onLeft ? leftX : rightX)
        : rtl ? anchor.x + anchorWidth - width : anchor.x)))
    y: Math.round(Math.max(edge, Math.min(endY, ownerRow ? anchor.y - inset
        : above ? anchor.y - height - style.offset : anchor.y + anchorHeight + style.offset)))
    transformOrigin: ownerRow ? (onLeft ? Item.TopRight : Item.TopLeft)
        : above ? (rtl ? Item.BottomRight : Item.BottomLeft) : (rtl ? Item.TopRight : Item.TopLeft)
    NumberAnimation on scale {
        id: emergence
        from: 0.9; to: 1
        duration: panel.style.motion.duration
        easing.type: panel.style.motion.type
        easing.bezierCurve: panel.style.motion.bezierCurve
    }

    function focusAt(index) {
        const row = rows.itemAt((index + rows.count) % rows.count);
        if (row)
            row.takeFocus();
    }
    function navigate(event, row) {
        const key = event.key;
        const back = key === Qt.Key_Escape || key === Qt.Key_Back || (depth && key === (rtl ? Qt.Key_Right : Qt.Key_Left));
        const activate = key === Qt.Key_Return || key === Qt.Key_Enter || key === Qt.Key_Space
            || (row.entry.children && key === (rtl ? Qt.Key_Left : Qt.Key_Right));
        let next = row.index;
        if (key === Qt.Key_Up || key === Qt.Key_Backtab)
            --next;
        else if (key === Qt.Key_Down || key === Qt.Key_Tab)
            ++next;
        else if (key === Qt.Key_Home || key === Qt.Key_End)
            next = key === Qt.Key_Home ? 0 : rows.count - 1;
        else if (!back && !activate) {
            if (event.text.length !== 1 || !event.text.trim().length)
                return;
            for (let i = 1; i <= rows.count; ++i) {
                next = (row.index + i) % rows.count;
                if (entries[next].text.toLocaleLowerCase().startsWith(event.text.toLocaleLowerCase()))
                    break;
            }
        }
        event.accepted = true;
        session.pendingHover = null;
        session.keyboard = true;
        if (back)
            session.back();
        else if (!activate)
            focusAt(next);
        else if (!event.isAutoRepeat)
            session.activate(row, false);
    }

    component Label: Text {
        required property QtObject typography
        font.family: typography.family
        font.pixelSize: typography.pixelSize
        font.weight: typography.weight
        font.letterSpacing: typography.letterSpacing
        textFormat: Text.PlainText
        elide: Text.ElideRight
        horizontalAlignment: panel.rtl ? Text.AlignRight : Text.AlignLeft
        Accessible.ignored: true
    }
    // Draw one continuous surface per group, independent of the scrolling rows.
    Canvas {
        id: backdrop
        readonly property real bleed: panel.style.shadowBlur + panel.style.shadowOffset
        readonly property color tint: panel.menu.containerColor
        readonly property color shade: Theme.colors.shadow
        readonly property real radius: panel.corner
        readonly property var breaks: {
            const gaps = [];
            if (!panel.scrolling) {
                for (let i = 1; i < rows.count; ++i) {
                    const row = rows.itemAt(i);
                    if (row && row.gap)
                        gaps.push(row.y + panel.inset);
                }
            }
            return gaps;
        }
        anchors.fill: parent
        anchors.margins: -bleed
        onBreaksChanged: requestPaint()
        onTintChanged: requestPaint()
        onShadeChanged: requestPaint()
        onRadiusChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.clearRect(0, 0, width, height);
            ctx.beginPath();
            let start = 0;
            for (const end of breaks.concat(panel.height)) {
                const corner = Math.min(radius, panel.width / 2, (end - start) / 2);
                if (corner > 0)
                    ctx.roundedRect(bleed, bleed + start, panel.width, end - start, corner, corner);
                start = end + panel.style.gap;
            }
            ctx.shadowColor = ColorScheme.applyAlpha(shade, panel.style.shadowOpacity);
            ctx.shadowOffsetY = panel.style.shadowOffset;
            ctx.shadowBlur = panel.style.shadowBlur;
            ctx.fillStyle = tint;
            ctx.fill();
        }
    }
    MouseArea { anchors.fill: parent }
    Flickable {
        id: viewport
        objectName: "menuViewport-" + panel.depth
        anchors.fill: parent
        clip: panel.scrolling
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.VerticalFlick
        contentWidth: width
        contentHeight: column.height
        interactive: panel.scrolling
        onMovementStarted: {
            panel.session.keyboard = false;
            panel.session.pendingHover = null;
            if (panel.session.panels.length <= panel.depth + 1)
                return;
            const owner = panel.session.panels[panel.depth + 1].ownerRow;
            panel.session.trim(panel.depth + 1);
            owner.forceActiveFocus(Qt.MouseFocusReason);
        }
        Column {
            id: column
            Repeater {
                id: rows
                model: panel.entries
                delegate: Item {
                    id: row
                    required property int index
                    required property var modelData
                    readonly property var entry: modelData
                    readonly property var path: panel.prefix.concat(index)
                    // Submenus use layout coordinates, not the parent's animated scale.
                    readonly property point panelPosition: Qt.point(panel.x, panel.y + y + before - viewport.contentY)
                    readonly property bool available: entry.enabled !== false
                    readonly property bool chosen: panel.menu.selectedPaths.some(p => p.join() === path.join())
                    readonly property bool branch: panel.session.panels[panel.depth + 1]?.ownerRow === row
                    readonly property bool gap: !panel.scrolling && entry.groupBreak === "gap"
                    readonly property bool first: !index || gap
                    readonly property bool last: index === panel.entries.length - 1
                        || (!panel.scrolling && panel.entries[index + 1]?.groupBreak === "gap")
                    readonly property real before: entry.groupBreak ? panel.inset * 2 + panel.style.gap : first ? panel.inset : 0
                    readonly property real after: index === panel.entries.length - 1 ? panel.inset : 0
                    readonly property real pad: panel.style.horizontalPadding
                    readonly property real spacing: panel.style.spacing
                    readonly property bool visualFocus: activeFocus && panel.session.keyboard
                    readonly property real trailing: (tail.text ? Math.min(tail.implicitWidth, panel.style.maximumWidth / 3) + spacing : 0)
                        + (badge.active ? badge.width + spacing : 0) + (endIcon.text ? endIcon.width + spacing : 0)
                    readonly property real targetHeight: Math.max(panel.style.targetHeight, surface.height)
                    readonly property color ink: !available ? ColorScheme.applyAlpha(Theme.colors.onSurface,
                        Appearance.button.disabledContentOpacity) : chosen ? panel.menu.selectedContentColor : panel.menu.contentColor
                    readonly property color detail: !available || chosen ? ink : panel.menu.secondaryColor
                    objectName: "menuItem-" + path.join("-")
                    implicitWidth: panel.labelStart + pad + trailing + Math.max(title.implicitWidth, support.implicitWidth)
                    width: panel.width
                    height: before + targetHeight + after
                    Accessible.role: Accessible.MenuItem
                    Accessible.name: entry.text
                    Accessible.description: [entry.supportingText, entry.trailingText, badge.active ? entry.badge : "",
                        !available ? qsTr("Disabled") : ""].filter(Boolean).join(", ")
                    Accessible.focusable: true
                    Accessible.checkable: panel.menu.selectionMode !== "action" && !entry.children
                    Accessible.checked: chosen
                    Accessible.onPressAction: panel.session.activate(row, false)
                    Keys.onPressed: event => panel.navigate(event, row)
                    function takeFocus() {
                        forceActiveFocus(panel.session.keyboard ? Qt.TabFocusReason : Qt.MouseFocusReason);
                        viewport.contentY = Math.max(0, Math.min(y, Math.max(viewport.contentY,
                            y + height - viewport.height)));
                    }
                    Rectangle {
                        visible: !!row.entry.groupBreak && !row.gap
                        x: row.pad
                        width: Math.max(0, parent.width - 2 * x)
                        y: Math.floor(row.before / 2)
                        height: 1
                        color: Theme.colors.outlineVariant
                    }
                    Rectangle {
                        id: surface
                        x: panel.inset
                        y: row.before + (row.targetHeight - height) / 2
                        width: Math.max(0, row.width - x * 2)
                        height: Math.max(panel.style.itemHeight, labels.height + 2 * panel.style.verticalPadding)
                        radius: row.chosen || row.branch || row.first || row.last ? panel.style.selectedRadius : panel.style.itemRadius
                        color: row.chosen ? panel.menu.selectedContainerColor : "transparent"
                        Behavior on radius { NumberAnimation { duration: panel.style.motion.duration } }
                        StateLayer {
                            objectName: "menuItemState"
                            anchors.fill: parent
                            layerRadius: parent.radius
                            color: row.ink
                            enabled: row.available
                            hovered: pointer.containsMouse
                            pressed: pointer.pressed
                            focused: row.visualFocus
                        }
                        RippleEffect {
                            id: ripple
                            anchors.fill: parent
                            enabled: row.available
                            shapeRadius: parent.radius
                            color: row.ink
                        }
                        Rectangle {
                            objectName: "menuItemFocus"
                            anchors.fill: parent
                            visible: row.visualFocus
                            radius: parent.radius
                            color: "transparent"
                            border.width: Appearance.button.focusThickness
                            border.color: panel.menu.focusIndicatorColor
                        }
                    }
                    Item {
                        y: row.before
                        width: parent.width
                        height: row.targetHeight
                        clip: true
                        MaterialSymbol {
                            x: panel.rtl ? parent.width - row.pad - width : row.pad
                            anchors.verticalCenter: parent.verticalCenter
                            iconSize: panel.style.iconSize
                            width: iconSize
                            visible: row.chosen
                            text: "check"
                            color: row.detail
                            Accessible.ignored: true
                        }
                        MaterialSymbol {
                            readonly property real offset: row.pad + panel.checkColumn
                            x: panel.rtl ? parent.width - offset - width : offset
                            anchors.verticalCenter: parent.verticalCenter
                            iconSize: panel.style.iconSize
                            width: iconSize
                            text: row.entry.iconName ?? ""
                            color: row.detail
                            Accessible.ignored: true
                        }
                        Column {
                            id: labels
                            anchors.verticalCenter: parent.verticalCenter
                            x: panel.rtl ? row.pad + row.trailing : panel.labelStart
                            width: Math.max(0, parent.width - panel.labelStart - row.pad - row.trailing)
                            Label {
                                id: title
                                objectName: "menuItemTitle"
                                width: parent.width
                                text: row.entry.text
                                color: row.ink
                                typography: panel.style.label
                            }
                            Label {
                                id: support
                                visible: !!text
                                width: parent.width
                                text: row.entry.supportingText ?? ""
                                color: row.detail
                                typography: panel.style.supporting
                            }
                        }
                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            x: panel.rtl ? row.pad : parent.width - row.pad - width
                            layoutDirection: panel.rtl ? Qt.RightToLeft : Qt.LeftToRight
                            spacing: row.spacing
                            Label {
                                id: tail
                                anchors.verticalCenter: parent.verticalCenter
                                visible: !!text
                                width: Math.min(implicitWidth, panel.style.maximumWidth / 3)
                                text: row.entry.trailingText ?? ""
                                color: row.detail
                                typography: panel.style.trailing
                            }
                            Badge {
                                id: badge
                                anchors.verticalCenter: parent.verticalCenter
                                value: row.entry.badge
                                shown: value !== undefined
                            }
                            MaterialSymbol {
                                id: endIcon
                                anchors.verticalCenter: parent.verticalCenter
                                visible: !!text
                                iconSize: panel.style.iconSize
                                width: iconSize
                                text: row.entry.children ? (panel.rtl ? "chevron_left" : "chevron_right")
                                    : row.entry.trailingIconName ?? ""
                                color: row.detail
                                Accessible.ignored: true
                            }
                        }
                        MouseArea {
                            id: pointer
                            anchors.fill: parent
                            hoverEnabled: true
                            onPositionChanged: mouse => {
                                // Scaling the panel moves local coordinates under a stationary cursor.
                                const pos = mapToItem(null, mouse.x, mouse.y);
                                const previous = panel.session.pointerPosition;
                                const moved = Math.round(pos.x) !== Math.round(previous.x)
                                    || Math.round(pos.y) !== Math.round(previous.y);
                                panel.session.pointerPosition = pos;
                                if (moved && !pressed && !emergence.running && !viewport.moving && panel.menu.opened) {
                                    panel.session.keyboard = false;
                                    panel.session.pendingHover = row;
                                }
                            }
                            onExited: if (panel.session.pendingHover === row) panel.session.pendingHover = null
                            onPressed: mouse => {
                                panel.session.keyboard = false;
                                panel.session.pendingHover = null;
                                ripple.startAt(mouse.x - surface.x, mouse.y + row.before - surface.y);
                            }
                            onReleased: ripple.finish()
                            onCanceled: ripple.clear()
                            onClicked: panel.session.activate(row, false)
                        }
                    }
                }
            }
        }
    }
    Rectangle {
        visible: panel.scrolling
        width: panel.style.scrollWidth
        height: viewport.visibleArea.heightRatio * panel.height
        x: panel.rtl ? 0 : panel.width - width
        y: viewport.visibleArea.yPosition * panel.height
        radius: width / 2
        color: panel.menu.secondaryColor
    }
}
