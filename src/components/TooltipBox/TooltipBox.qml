pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

Item {
    id: root

    property int positioning: TooltipAnchorPosition.Above
    property real spacingBetweenTooltipAndAnchor: TooltipDefaults.spacingBetweenTooltipAndAnchor
    required property Component tooltip
    property TooltipState state: TooltipState {}
    property bool focusable: false
    property bool enableUserInput: true
    property bool hasAction: false
    default property alias content: anchorHost.data

    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property Item _anchorChild: anchorHost.children.length > 0 ? anchorHost.children[0] : anchorHost
    readonly property bool _childHovered: hoverWatch.hovered
    readonly property bool _childFocused: _anchorChild ? (!!_anchorChild.visualFocus || !!_anchorChild.activeFocus) : false

    implicitWidth: anchorHost.childrenRect.width
    implicitHeight: anchorHost.childrenRect.height
    LayoutMirroring.childrenInherit: true

    Item {
        id: anchorHost
        width: root.width
        height: root.height
        HoverHandler { id: hoverWatch; enabled: root.enableUserInput }
    }

    Timer {
        id: showTimer
        interval: Appearance.tooltip.showDelay
        onTriggered: if (root.state) root.state.show()
    }

    Timer {
        id: hideTimer
        interval: Appearance.tooltip.dismissDelay
        running: popup.visible && root.state && !root.state.isPersistent && !root._childHovered && !tipHover.hovered
        onTriggered: if (root.state) root.state.dismiss()
    }

    on_ChildHoveredChanged: {
        if (!enableUserInput || !state || state.isPersistent) return;
        if (_childHovered) showTimer.restart();
        else showTimer.stop();
    }

    on_ChildFocusedChanged: {
        if (!enableUserInput || !state || state.isPersistent) return;
        if (_childFocused && _anchorChild?.visualFocus) state.show();
        else if (!_childFocused && !_childHovered) state.dismiss();
    }

    T.Popup {
        id: popup
        objectName: "tooltipBoxPopup"
        parent: root
        implicitWidth: contentItem.implicitWidth
        implicitHeight: contentItem.implicitHeight
        visible: root.enabled && root.visible && !!root.state && root.state.isVisible
        modal: false
        dim: false
        focus: root.focusable || root.hasAction
        padding: 0
        margins: Appearance.tooltip.edgePadding
        closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutsideParent
        // Load before positioning on first show; keep custom content alive across dismissals.
        onAboutToShow: tipLoader.active = true
        onClosed: if (root.state && root.state.isVisible) root.state.dismiss()

        readonly property point anchorPos: visible && root.parent && root.T.Overlay.overlay
            ? root.parent.mapToItem(root.T.Overlay.overlay, root.x, root.y) : Qt.point(0, 0)
        readonly property real gap: root.spacingBetweenTooltipAndAnchor
        readonly property int effPos: {
            if (root.positioning === TooltipAnchorPosition.Start)
                return root._rtl ? TooltipAnchorPosition.Right : TooltipAnchorPosition.Left;
            if (root.positioning === TooltipAnchorPosition.End)
                return root._rtl ? TooltipAnchorPosition.Left : TooltipAnchorPosition.Right;
            return root.positioning;
        }
        readonly property bool placedBelow: {
            if (effPos === TooltipAnchorPosition.Below) return true;
            if (effPos === TooltipAnchorPosition.Above)
                return (anchorPos.y - height - gap) < Appearance.tooltip.edgePadding;
            return false;
        }

        // Use anchor-relative coordinates so Qt tracks movement of enclosing layouts and Flickables.
        x: Math.round(effPos === TooltipAnchorPosition.Left ? -width - gap
            : effPos === TooltipAnchorPosition.Right ? root.width + gap : (root.width - width) / 2)
        y: Math.round(effPos === TooltipAnchorPosition.Above || effPos === TooltipAnchorPosition.Below
            ? (placedBelow ? root.height + gap : -height - gap) : (root.height - height) / 2)

        background: Item {}
        contentItem: Item {
            implicitWidth: tipLoader.implicitWidth
            implicitHeight: tipLoader.implicitHeight
            HoverHandler { id: tipHover }
            Loader {
                id: tipLoader
                active: false
                sourceComponent: root.tooltip
                onLoaded: {
                    if (item && "_caretAtTop" in item)
                        item._caretAtTop = Qt.binding(() => popup.placedBelow);
                }
            }
        }
    }
}
