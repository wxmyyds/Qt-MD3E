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
    readonly property real iconColumn: style.iconSize + style.spacing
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
    readonly property real groupPadding: style.groupPadding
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
    readonly property real anchorHeight: ownerRow ? ownerRow.targetHeight : session.point ? 0 : session.anchor?.height ?? 0
    readonly property real anchorGap: session.point ? 0 : style.offset
    readonly property real alignedX: {
        const start = anchor.x;
        const end = anchor.x + anchorWidth - width;
        const preferred = rtl ? end : start;
        const alternate = rtl ? start : end;
        if ((preferred < edge || preferred > endX) && alternate >= edge && alternate <= endX)
            return alternate;
        return preferred;
    }
    readonly property real alignedY: {
        const below = anchor.y + anchorHeight + anchorGap;
        if (below <= endY)
            return below;
        const above = anchor.y - height - anchorGap;
        if (above >= edge)
            return above;
        return anchor.y - height / 2;
    }
    readonly property real rightX: anchor.x + anchorWidth + style.offset
    readonly property real leftX: anchor.x - width - style.offset
    readonly property bool onLeft: rtl ? leftX >= edge || rightX > endX : rightX > endX && leftX >= edge
    property real corner: !active ? style.inactiveRadius : depth ? style.activeRadius : style.radius
    Behavior on corner { MenuMotion { spec: panel.style.motion } }
    readonly property bool inStack: session.panels[depth] === panel
    objectName: inStack ? "menuPanel-" + depth : ""
    Accessible.role: Accessible.PopupMenu
    Accessible.name: ownerRow ? ownerRow.entry.text : menu.Accessible.name
    width: Math.max(0, Math.min(session.width - 2 * edge, style.maximumWidth, preferredWidth))
    height: Math.max(0, Math.min(session.height - 2 * edge, column.height))
    x: Math.round(Math.max(edge, Math.min(endX, ownerRow ? (onLeft ? leftX : rightX)
        : alignedX)))
    y: Math.round(Math.max(edge, Math.min(endY, ownerRow ? anchor.y - groupPadding
        : alignedY)))
    property bool presented: false
    property real expansion: presented ? 1 : style.closedScale
    opacity: presented ? 1 : 0
    enabled: presented
    Behavior on opacity { MenuMotion { spec: panel.style.effectsMotion } }
    Behavior on expansion { MenuMotion { id: emergence; spec: panel.style.motion } }
    // Midpoint of the overlap, or the nearest edge for disjoint bounds.
    function pivot(start, length, extent) {
        return (Math.min(extent, Math.max(0, start)) + Math.min(extent, Math.max(0, start + length))) / 2;
    }
    transform: Scale {
        origin.x: panel.pivot(panel.anchor.x - panel.x, panel.anchorWidth, panel.width)
        origin.y: panel.pivot(panel.anchor.y - panel.y, panel.anchorHeight, panel.height)
        xScale: panel.expansion
        yScale: panel.expansion
    }
    function retire() {
        presented = false;
        destroy(style.effectsMotion.duration);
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
                        gaps.push(row.y + panel.groupPadding);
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
                const top = start === 0 ? corner : Math.min(corner, panel.style.inactiveRadius);
                const bottom = end === panel.height ? corner : Math.min(corner, panel.style.inactiveRadius);
                const right = bleed + panel.width;
                const y = bleed + start;
                const base = bleed + end;
                ctx.moveTo(bleed + top, y);
                ctx.arcTo(right, y, right, base, top);
                ctx.arcTo(right, base, bleed, base, bottom);
                ctx.arcTo(bleed, base, bleed, y, bottom);
                ctx.arcTo(bleed, y, right, y, top);
                ctx.closePath();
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
                    readonly property bool gap: !panel.scrolling && entry.groupBreak === "gap"
                    readonly property bool first: !index || gap
                    readonly property bool last: index === panel.entries.length - 1
                        || (!panel.scrolling && panel.entries[index + 1]?.groupBreak === "gap")
                    readonly property real before: entry.groupBreak ? panel.groupPadding * 2 + panel.style.gap
                        : first ? panel.groupPadding : 0
                    readonly property real after: index === panel.entries.length - 1 ? panel.groupPadding : 0
                    readonly property real pad: panel.style.horizontalPadding
                    readonly property bool hasIcon: !!entry.iconName
                    property real checkSpace: chosen || hasIcon ? panel.iconColumn : 0
                    Behavior on checkSpace { MenuMotion { spec: panel.style.motion } }
                    readonly property real labelStart: pad + Math.max(0, checkSpace)
                    readonly property real maxLeading: hasIcon || (panel.menu.selectionMode !== "action" && !entry.children)
                        ? panel.iconColumn : 0
                    readonly property real spacing: panel.style.spacing
                    readonly property bool visualFocus: activeFocus && panel.session.keyboard
                    readonly property bool submenuActive: panel.session.panels[panel.depth + 1]?.ownerRow === row
                    readonly property real trailing: (tail.text ? Math.min(tail.implicitWidth, panel.style.maximumWidth / 3) + spacing : 0)
                        + (badge.active ? badge.width + spacing : 0) + (endIcon.text ? endIcon.width + spacing : 0)
                    readonly property real targetHeight: Math.max(panel.style.targetHeight, surface.height)
                    readonly property color foreground: chosen ? panel.menu.selectedContentColor : panel.menu.contentColor
                    readonly property color ink: available ? foreground : ColorScheme.applyAlpha(foreground, panel.style.disabledOpacity)
                    readonly property color detail: !available || chosen ? ink : panel.menu.secondaryColor
                    objectName: panel.inStack ? "menuItem-" + path.join("-") : ""
                    implicitWidth: 2 * pad + maxLeading + trailing + Math.max(title.implicitWidth, support.implicitWidth)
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
                        x: panel.style.padding
                        y: row.before + (row.targetHeight - height) / 2
                        width: Math.max(0, row.width - x * 2)
                        height: Math.max(panel.style.itemHeight, labels.height + 2 * panel.style.verticalPadding)
                        property real upper: row.chosen || row.first ? panel.style.selectedRadius : panel.style.itemRadius
                        property real lower: row.chosen || row.last ? panel.style.selectedRadius : panel.style.itemRadius
                        topLeftRadius: upper
                        topRightRadius: upper
                        bottomLeftRadius: lower
                        bottomRightRadius: lower
                        color: row.chosen && (row.available || panel.menu.vibrant) ? panel.menu.selectedContainerColor
                            : ColorScheme.applyAlpha(panel.menu.selectedContainerColor, row.chosen ? panel.style.disabledOpacity : 0)
                        Behavior on upper { MenuMotion { spec: panel.style.motion } }
                        Behavior on lower { MenuMotion { spec: panel.style.motion } }
                        Behavior on color {
                            ColorAnimation {
                                duration: panel.style.effectsMotion.duration
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: panel.style.effectsMotion.curve
                            }
                        }
                        // Turn the shared feedback layers' leading/trailing corners into top/bottom corners.
                        StateLayer {
                            objectName: "menuItemState"
                            anchors.centerIn: parent
                            width: parent.height
                            height: parent.width
                            rotation: 90
                            leftRadius: surface.upper
                            rightRadius: surface.lower
                            color: row.ink
                            enabled: row.available
                            hovered: pointer.containsMouse || row.submenuActive
                            visible: !ripple.active
                            focused: row.visualFocus
                        }
                        RippleEffect {
                            id: ripple
                            objectName: "menuItemRipple"
                            anchors.centerIn: parent
                            width: parent.height
                            height: parent.width
                            rotation: 90
                            enabled: row.available
                            leftRadius: surface.upper
                            rightRadius: surface.lower
                            color: row.ink
                        }
                        Rectangle {
                            objectName: "menuItemFocus"
                            anchors.fill: parent
                            visible: row.visualFocus
                            topLeftRadius: surface.upper
                            topRightRadius: surface.upper
                            bottomLeftRadius: surface.lower
                            bottomRightRadius: surface.lower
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
                        Item {
                            objectName: "menuLeading"
                            x: panel.rtl ? parent.width - row.pad - width : row.pad
                            width: Math.max(0, row.checkSpace)
                            height: parent.height
                            // Reveal the icon and its gap together, never over the label.
                            clip: width < panel.iconColumn
                            opacity: row.chosen || row.hasIcon ? 1 : 0
                            Behavior on opacity { MenuMotion { spec: panel.style.effectsMotion } }
                            MaterialSymbol {
                                objectName: "menuLeadingIcon"
                                x: panel.rtl ? row.spacing : parent.width - panel.iconColumn
                                anchors.verticalCenter: parent.verticalCenter
                                iconSize: panel.style.iconSize
                                width: iconSize
                                text: row.hasIcon && !row.chosen ? row.entry.iconName : "check"
                                color: row.detail
                                Accessible.ignored: true
                            }
                        }
                        Column {
                            id: labels
                            anchors.verticalCenter: parent.verticalCenter
                            x: panel.rtl ? row.pad + row.trailing : row.labelStart
                            width: Math.max(0, parent.width - row.labelStart - row.pad - row.trailing)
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
                                objectName: "menuSupport"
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
                                objectName: "menuTail"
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
                                objectName: "menuTrailingIcon"
                                anchors.verticalCenter: parent.verticalCenter
                                visible: !!text
                                iconSize: panel.style.iconSize
                                width: iconSize
                                text: row.entry.children ? (panel.rtl ? "arrow_left" : "arrow_right")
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
                                const origin = mapToItem(ripple, mouse.x, mouse.y);
                                ripple.startAt(origin.x, origin.y);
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
        objectName: "menuScrollIndicator-" + panel.depth
        visible: panel.scrolling
        width: panel.style.scrollWidth
        readonly property real inset: Math.min(panel.corner, panel.height / 4)
        readonly property real track: panel.height - 2 * inset
        height: viewport.visibleArea.heightRatio * track
        x: panel.rtl ? 0 : panel.width - width
        y: inset + viewport.visibleArea.yPosition * track
        radius: width / 2
        color: panel.menu.secondaryColor
    }
}
