import QtQuick
import QtQuick.Templates as T
import MD3E.Theme
import MD3E.Icons
import MD3E.Color

T.Popup {
    id: popup
    required property T.Control owner
    property bool prompt: false
    property alias body: custom.contentItem
    readonly property QtObject spec: Appearance.dialog
    readonly property bool full: !prompt && owner.fullScreen
    readonly property bool locked: !prompt && owner.alert
    readonly property bool interactive: visible && !finishing
    readonly property bool labelsValid: confirm.valid && (cancel.valid || (!prompt && !cancel.text.length))
    property bool finishing: false
    property bool acceptedResult: false
    property Item opener
    property bool keyboard: false
    signal confirmed()
    signal canceled()
    signal resolved(bool ok)

    parent: owner.T.Overlay.overlay
    width: parent ? parent.width : 0
    height: parent ? parent.height : 0
    padding: 0
    margins: 0
    modal: true
    dim: false
    focus: true
    closePolicy: T.Popup.NoAutoClose

    function present() {
        opener = owner.Window.window.activeFocusItem;
        keyboard = opener instanceof T.Control && opener.visualFocus;
        acceptedResult = false;
        finishing = false;
        scroll.contentY = 0;
        open();
        Qt.callLater(focusFirst);
    }
    function focusFirst() {
        if (!interactive) return;
        const first = panel.nextItemInFocusChain(true);
        first.forceActiveFocus(keyboard ? Qt.TabFocusReason : Qt.OtherFocusReason);
    }
    function finish(ok) {
        if (!interactive) return;
        finishing = true;
        acceptedResult = ok;
        close();
        resolved(ok);
    }
    onClosed: {
        if (opener && opener.enabled && opener.visible && opener.Window.window === owner.Window.window)
            opener.forceActiveFocus(keyboard ? Qt.TabFocusReason : Qt.OtherFocusReason);
        opener = null;
    }
    enter: Transition {
        DialogMotion { target: popup; property: "opacity"; from: 0; to: 1 }
        DialogMotion { target: panel; property: "scale"; from: popup.spec.enterScale; to: 1; spatial: true }
    }
    exit: Transition { DialogMotion { target: popup; property: "opacity"; to: 0 } }

    contentItem: Item {
        LayoutMirroring.enabled: popup.owner.mirrored
        LayoutMirroring.childrenInherit: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape || event.key === Qt.Key_Back) {
                event.accepted = true;
                if (!event.isAutoRepeat && !popup.locked && popup.interactive) popup.canceled();
            } else if (scroll.interactive && (event.key === Qt.Key_PageUp || event.key === Qt.Key_PageDown)) {
                event.accepted = true;
                scroll.moveTo(scroll.contentY + (event.key === Qt.Key_PageDown ? scroll.height : -scroll.height));
            }
        }
        Rectangle {
            objectName: "dialogScrim"
            anchors.fill: parent
            color: ColorScheme.applyAlpha(popup.owner.scrimColor, popup.spec.scrimOpacity)
            visible: !popup.full
            MouseArea {
                anchors.fill: parent
                onClicked: mouse => {
                    const pos = mapToItem(panel, mouse.x, mouse.y);
                    if (!panel.contains(pos) && popup.interactive && !popup.locked && popup.owner.dismissOnClickOutside)
                        popup.canceled();
                }
            }
        }
        Rectangle {
            id: panel
            objectName: "dialogPanel"
            readonly property real pad: popup.spec.padding
            readonly property real gap: popup.spec.gap
            readonly property real margin: popup.width < popup.spec.compactLimit ? popup.spec.margin : popup.spec.wideMargin
            readonly property real bodyWidth: Math.max(0, width - 2 * pad)
            readonly property bool hasBody: description.text.length > 0 || custom.height > 0
            readonly property real bodyTop: popup.full ? popup.spec.headerHeight : heading.y + heading.height
                + (hasBody && (heading.height || symbol.height) ? gap : 0)
            readonly property real bodyBottom: popup.full ? 0 : actions.height + pad + (hasBody ? pad : 0)
            anchors.centerIn: parent
            width: popup.full ? popup.width : Math.max(0, Math.min(popup.width - 2 * margin, popup.spec.maxWidth,
                Math.max(popup.spec.minWidth, popup.owner.preferredWidth)))
            height: popup.full ? popup.height : Math.max(0, Math.min(popup.height - 2 * popup.spec.margin,
                bodyTop + scroll.contentHeight + bodyBottom))
            radius: popup.full ? 0 : popup.spec.radius
            color: popup.full ? popup.owner.fullScreenColor : popup.owner.containerColor
            Accessible.role: Accessible.Dialog
            Accessible.name: popup.prompt ? heading.text : popup.owner.Accessible.name || heading.text || description.text
            Accessible.description: description.text

            Rectangle {
                objectName: "dialogHeader"
                anchors.top: parent.top
                width: parent.width; height: popup.spec.headerHeight
                visible: popup.full
                color: !scroll.atYBeginning ? popup.owner.scrolledHeaderColor : popup.owner.fullScreenColor
                Behavior on color { ColorAnimation { duration: popup.spec.duration } }
            }
            IconButton {
                id: closeAction
                objectName: "dialogClose"
                visible: popup.full
                anchors.left: parent.left; anchors.leftMargin: popup.spec.actionGap
                y: (popup.spec.headerHeight - height) / 2
                variant: "standard"; iconName: "close"; text: popup.owner.closeText
                iconSize: popup.spec.icon; contentColor: popup.owner.titleColor
                onClicked: popup.canceled()
            }
            MaterialSymbol {
                id: symbol
                text: popup.full || popup.prompt ? "" : popup.owner.iconName
                visible: text.length > 0
                width: popup.spec.icon; height: text.length ? width : 0
                iconSize: width; color: popup.owner.iconColor
                anchors.horizontalCenter: parent.horizontalCenter
                y: panel.pad; Accessible.ignored: true
            }
            Text {
                id: heading
                objectName: "dialogTitle"
                readonly property QtObject styleToken: popup.full ? Typography.titleLarge : Typography.headlineSmall
                text: popup.prompt ? popup.owner.discardTitle : popup.owner.title
                textFormat: Text.PlainText
                anchors.left: parent.left
                anchors.leftMargin: popup.full ? closeAction.width + 2 * popup.spec.actionGap : panel.pad
                width: popup.full ? Math.max(0, panel.width - anchors.leftMargin - confirm.width - 2 * popup.spec.actionGap) : panel.bodyWidth
                y: popup.full ? (popup.spec.headerHeight - height) / 2 : panel.pad + symbol.height + (symbol.height && text.length ? panel.gap : 0)
                height: text.length ? implicitHeight : 0
                horizontalAlignment: symbol.height ? Text.AlignHCenter : Text.AlignLeft
                wrapMode: Text.Wrap; maximumLineCount: popup.full ? 1 : 4; elide: Text.ElideRight
                font.family: styleToken.family; font.pixelSize: styleToken.pixelSize; font.weight: styleToken.weight
                color: popup.owner.titleColor
            }
            Flickable {
                id: scroll
                objectName: "dialogScroll"
                y: panel.bodyTop; width: panel.width
                height: Math.max(0, panel.height - panel.bodyTop - panel.bodyBottom)
                readonly property real verticalPadding: popup.full ? panel.pad : 0
                contentWidth: width; contentHeight: custom.y + custom.height + verticalPadding
                interactive: contentHeight > height
                clip: true; boundsBehavior: Flickable.StopAtBounds
                flickableDirection: Flickable.VerticalFlick
                function moveTo(offset) {
                    cancelFlick();
                    contentY = Math.max(0, Math.min(contentHeight - height, offset));
                }
                function reveal() {
                    if (!interactive || !popup.interactive) return;
                    const item = popup.owner.Window.window?.activeFocusItem;
                    let ancestor = item;
                    while (ancestor && ancestor !== custom) ancestor = ancestor.parent;
                    if (!ancestor) return;
                    const y = item.mapToItem(contentItem, 0, 0).y;
                    if (y < contentY) moveTo(y);
                    else if (y + item.height > contentY + height) moveTo(y + item.height - height);
                }
                onHeightChanged: if (popup.opened) Qt.callLater(reveal)
                Connections {
                    target: popup.owner.Window.window
                    enabled: popup.interactive && scroll.interactive
                    function onActiveFocusItemChanged() { scroll.reveal(); }
                }
                Text {
                    id: description
                    objectName: "dialogDescription"
                    y: scroll.verticalPadding
                    x: panel.pad; width: panel.bodyWidth
                    height: text.length ? implicitHeight : 0
                    text: popup.prompt ? "" : popup.owner.supportingText
                    textFormat: Text.PlainText; wrapMode: Text.Wrap
                    horizontalAlignment: Text.AlignLeft
                    font.family: Typography.bodyMedium.family; font.pixelSize: Typography.bodyMedium.pixelSize
                    font.weight: Typography.bodyMedium.weight; font.letterSpacing: Typography.bodyMedium.letterSpacing
                    color: popup.owner.supportingColor
                }
                T.Control {
                    id: custom
                    x: panel.pad; width: panel.bodyWidth
                    y: description.y + description.height + (description.height && height > 0 ? panel.gap : 0)
                    height: implicitContentHeight
                    padding: 0; focusPolicy: Qt.NoFocus; Accessible.ignored: true
                }
            }
            Repeater {
                model: 2
                Divider {
                    required property int index
                    visible: scroll.interactive && (index ? !scroll.atYEnd : !scroll.atYBeginning)
                    y: scroll.y + (index ? scroll.height - height : 0)
                    width: panel.width; thickness: popup.spec.divider; color: popup.owner.dividerColor
                }
            }
            Item {
                id: actions
                objectName: "dialogActions"
                readonly property bool pair: !popup.full && cancel.text.length > 0
                readonly property bool stacked: pair && cancel.implicitWidth + popup.spec.actionGap + confirm.implicitWidth > width
                anchors.right: parent.right
                anchors.rightMargin: popup.full ? popup.spec.actionGap : panel.pad
                width: popup.full ? confirm.width : panel.bodyWidth
                height: stacked ? cancel.height + popup.spec.actionGap + confirm.height : confirm.height
                y: popup.full ? (popup.spec.headerHeight - height) / 2 : panel.height - panel.pad - height
                component Action: Button {
                    id: action
                    variant: "text"
                    contentColor: popup.owner.actionColor
                    width: Math.min(implicitWidth, popup.full ? Math.max(0, panel.width - closeAction.width - 4 * popup.spec.actionGap) : panel.bodyWidth)
                    contentItem: Text {
                        text: action.text; textFormat: Text.PlainText
                        font.family: Typography.labelLarge.family; font.pixelSize: action.effectiveFontSize
                        font.weight: Typography.labelLarge.weight; font.letterSpacing: Typography.labelLarge.letterSpacing
                        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                        wrapMode: popup.full ? Text.NoWrap : Text.Wrap
                        elide: popup.full ? Text.ElideRight : Text.ElideNone
                        color: action.effectiveContentColor
                        Accessible.ignored: true
                    }
                }
                Action {
                    id: cancel
                    objectName: "dialogCancel"
                    visible: actions.pair
                    anchors.right: parent.right
                    anchors.rightMargin: actions.stacked ? 0 : confirm.width + popup.spec.actionGap
                    y: actions.stacked ? confirm.height + popup.spec.actionGap : 0
                    text: popup.prompt ? popup.owner.keepEditingText : popup.owner.cancelText
                    onClicked: popup.canceled()
                }
                Action {
                    id: confirm
                    objectName: "dialogConfirm"
                    anchors.right: parent.right
                    enabled: popup.prompt || popup.owner.confirmEnabled
                    text: popup.prompt ? popup.owner.discardText : popup.owner.confirmText
                    onClicked: popup.confirmed()
                }
            }
        }
    }
}
