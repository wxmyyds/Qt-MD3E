pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Icons
import MD3E.Theme

Item {
    id: row

    required property var onClick
    required property Component text
    property Component icon: null
    property color containerColor: Theme.colors.primaryContainer
    property color contentColor: FloatingActionButtonDefaults.contentColorFor(containerColor)
    property QtObject interactionSource: null

    readonly property bool _isFabMenuItem: true
    readonly property Item _menu: {
        for (let p = parent; p; p = p.parent)
            if ("_isFabMenu" in p) return p;
        return null;
    }
    readonly property int _index: _menu ? _menu._items.indexOf(row) : 0
    readonly property int _count: _menu ? _menu._items.length : 1
    readonly property bool _revealed: !_menu || (_index >= _count - _menu._revealedCount)
    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property bool _alignEnd: !_menu || _menu._alignEnd
    readonly property real _pad: Appearance.fabMenu.itemHorizontalPadding
    readonly property real _gap: Appearance.fabMenu.itemIconSpacing
    readonly property real _height: Appearance.fabMenu.itemHeight
    readonly property real _iconSize: Appearance.fabMenu.itemIconSize
    readonly property QtObject _font: Appearance.fabMenu.itemFont
    readonly property real _naturalWidth: Math.max(_height,
        2 * _pad + (icon ? _iconSize + _gap : 0) + (textLoader.item ? textLoader.item.implicitWidth : 0))

    property real _extent: _revealed ? 1 : 0
    property real _alpha: _revealed ? 1 : 0
    property bool _ready: false
    Component.onCompleted: _ready = true

    Behavior on _extent {
        enabled: row._ready
        NumberAnimation {
            duration: Appearance.fabMenu.itemMotion.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Appearance.fabMenu.itemMotion.curve
        }
    }
    Behavior on _alpha {
        enabled: row._ready
        NumberAnimation {
            duration: Appearance.fabMenu.effectsMotion.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Appearance.fabMenu.effectsMotion.curve
        }
    }

    implicitWidth: _naturalWidth
    implicitHeight: _height
    width: Math.max(implicitWidth, button.width)
    height: implicitHeight
    visible: _alpha > 0.005
    LayoutMirroring.childrenInherit: true

    property var _styledItems: []
    function _styleItem(child) {
        if (!child || _styledItems.includes(child)) return;
        _styledItems.push(child);
        child.Accessible.ignored = true;
        if (child instanceof MaterialSymbol) {
            if (Qt.colorEqual(child.color, "#000000"))
                child.color = Qt.binding(() => row.contentColor);
            if (child.iconSize === 22)
                child.iconSize = Qt.binding(() => row._iconSize);
        } else if (child instanceof Text) {
            if (Qt.colorEqual(child.color, "#000000"))
                child.color = Qt.binding(() => row.contentColor);
            if (child.font.family !== Fonts.ui) {
                child.font.family = Qt.binding(() => row._font.family);
                child.font.pixelSize = Qt.binding(() => row._font.pixelSize);
                child.font.weight = Qt.binding(() => row._font.weight);
                child.font.letterSpacing = Qt.binding(() => row._font.letterSpacing);
            }
        }
    }

    T.AbstractButton {
        id: button
        objectName: "fabMenuItemButton"
        width: row._alpha > 0 ? row._naturalWidth * Math.max(0, row._extent) : 0
        height: row._height
        x: (row._alignEnd !== row._rtl) ? row.width - width : 0
        opacity: row._alpha
        enabled: row.enabled && row._revealed
        padding: 0
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        Accessible.role: Accessible.MenuItem
        Accessible.name: row.Accessible.name || (textLoader.item instanceof Text ? textLoader.item.text : "")
        Keys.forwardTo: [surface]
        onClicked: if (typeof row.onClick === "function") row.onClick()

        PointHandler { onActiveChanged: if (active) button.focusReason = Qt.MouseFocusReason }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        Binding { target: row.interactionSource; when: !!target; property: "hovered"; value: button.hovered }
        Binding { target: row.interactionSource; when: !!target; property: "focused"; value: button.visualFocus }
        Binding { target: row.interactionSource; when: !!target; property: "pressed"; value: button.down }

        background: ButtonSurface {
            id: surface
            objectName: "fabMenuItemSurface"
            control: button
            tokens: Appearance.button
            stateLayerColor: row.contentColor
            rippleColor: row.contentColor
            targetShape: Appearance.shapes.full
            animateSurface: false
            color: row.containerColor
        }

        contentItem: Item {
            clip: row._extent < 0.999

            RowLayout {
                id: contentRow
                spacing: row._gap
                anchors.verticalCenter: parent.verticalCenter
                x: (row._alignEnd !== row._rtl) ? parent.width - row._pad - width : row._pad

                Loader {
                    active: row.icon !== null
                    visible: active
                    sourceComponent: row.icon
                    Layout.alignment: Qt.AlignVCenter
                    readonly property color contentColor: row.contentColor
                    readonly property real iconSize: row._iconSize
                    onLoaded: row._styleItem(item)
                }

                Loader {
                    id: textLoader
                    sourceComponent: row.text
                    Layout.alignment: Qt.AlignVCenter
                    readonly property color contentColor: row.contentColor
                    onLoaded: row._styleItem(item)
                }
            }
        }
    }
}
