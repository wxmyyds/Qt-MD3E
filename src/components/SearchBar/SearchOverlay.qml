import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

Item {
    id: root
    required property SearchBarState state
    required property Component inputField
    required property Component content
    property real tonalElevation: 0
    property real shadowElevation: 0
    property SearchBarColors colors: SearchBarDefaults.colors()
    property QtObject properties: QtObject {
        property bool dismissOnBackPress: true
        property bool dismissOnClickOutside: true
    }

    property bool _full: false
    property bool _contained: false
    property bool _connected: false
    property real _shape: SearchBarDefaults.inputFieldShape
    property real _dropdownShape: Appearance.search.resultsRadius
    property real _gap: 0
    property real _maxRatio: Appearance.search.maxResultsRatio
    property color _scrim: "transparent"
    property rect _insets: Qt.rect(0, 0, 0, 0)

    readonly property QtObject _spec: Appearance.search
    readonly property Item _bar: state ? state._bar : null
    property bool _ready: false
    Component.onCompleted: _ready = true
    readonly property bool _show: _ready && visible && enabled && !!_bar?._available && state._present
    on_ShowChanged: {
        if (_show) popup.open();
        else popup.close();
    }

    Connections {
        target: root.state
        enabled: popup.opened
        function on_FocusResults() {
            const first = results.nextItemInFocusChain(true);
            let item = first;
            while (item && item !== results) item = item.parent;
            (item ? first : results).forceActiveFocus(Qt.TabFocusReason);
        }
    }

    T.Popup {
        id: popup
        objectName: "searchPopup"
        parent: root.T.Overlay.overlay
        width: parent ? parent.width : 0
        height: parent ? parent.height : 0
        padding: 0; margins: 0
        modal: true; dim: false; focus: true
        closePolicy: T.Popup.NoAutoClose

        function focusInput() {
            if (opened && input.item) input.item.forceActiveFocus(Qt.OtherFocusReason);
        }
        onOpened: Qt.callLater(focusInput)
        onClosed: if (root._bar && !root.state._present) root._bar._restoreFocus()

        contentItem: Item {
            id: scene
            readonly property QtObject spec: root._spec
            readonly property real p: root.state.progress
            readonly property point center: root._bar && popup.visible
                ? root._bar.mapToItem(scene, root._bar.width / 2, root._bar.height / 2) : Qt.point(0, 0)
            readonly property real startWidth: Math.min(root._bar?.width ?? 0, spec.maxWidth)
            readonly property real fullMargin: root._contained ? spec.expandedMargin : 0
            readonly property real available: Math.max(0, width - 2 * (root._full ? fullMargin : spec.expandedMargin))
            readonly property real finalWidth: root._full
                ? Math.max(0, available - root._insets.x - root._insets.width)
                : Math.min(available, spec.maxWidth, Math.max(spec.minWidth, startWidth + 2 * (spec.margin - spec.expandedMargin)))
            readonly property real finalX: root._full
                ? fullMargin + root._insets.x
                : Math.max(spec.expandedMargin, Math.min(center.x - finalWidth / 2, width - finalWidth - spec.expandedMargin))
            readonly property real startY: center.y - spec.barHeight / 2
            readonly property real finalY: root._full
                ? (root._contained ? spec.verticalPadding : 0) + root._insets.y
                : Math.max(spec.verticalPadding, Math.min(startY, height - spec.minResultsHeight - spec.barHeight - root._gap - spec.verticalPadding))
            readonly property bool showing: root.state.targetValue === SearchBarState.Expanded

            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape || event.key === Qt.Key_Back) {
                    event.accepted = true;
                    if (root.properties.dismissOnBackPress) root.state.animateToCollapsed();
                }
            }

            Rectangle {
                anchors.fill: parent
                color: root._full ? root.colors.containerColor : root._scrim
                opacity: scene.p
                MouseArea {
                    anchors.fill: parent
                    onClicked: mouse => {
                        if (!root._full && root.properties.dismissOnClickOutside
                            && !bar.contains(mapToItem(bar, mouse.x, mouse.y))
                            && !panel.contains(mapToItem(panel, mouse.x, mouse.y))) root.state.animateToCollapsed();
                    }
                }
            }

            // Connected docked card container (when _connected is true)
            SearchSurface {
                visible: root._connected
                x: bar.x
                y: bar.y
                width: bar.width
                height: bar.height + panel.height
                radius: root._shape * (1 - scene.p) + root._dropdownShape * scene.p
                baseColor: root.colors.containerColor
                tonalElevation: root.tonalElevation
                shadowElevation: root.shadowElevation
            }

            SearchSurface {
                id: bar
                objectName: "searchHeader"
                width: scene.startWidth + (scene.finalWidth - scene.startWidth) * scene.p
                height: root._full && !root._contained ? Math.max(scene.spec.barHeight, 72 * scene.p + scene.spec.barHeight * (1 - scene.p)) : scene.spec.barHeight
                x: (scene.center.x - scene.startWidth / 2) * (1 - scene.p) + scene.finalX * scene.p
                y: scene.startY + (scene.finalY - scene.startY) * scene.p
                radius: root._connected ? 0 : (root._full && !root._contained ? root._shape * (1 - scene.p) : root._shape)
                baseColor: root._connected ? "transparent" : (root._contained ? scene.spec.containerColor : root.colors.containerColor)
                tonalElevation: root._connected ? 0 : root.tonalElevation
                shadowElevation: root._connected ? 0 : root.shadowElevation

                Loader {
                    id: input
                    LayoutMirroring.enabled: root._bar?.LayoutMirroring.enabled ?? false
                    LayoutMirroring.childrenInherit: true
                    anchors.fill: parent
                    active: popup.visible
                    sourceComponent: root.inputField
                    onLoaded: if (popup.opened) Qt.callLater(popup.focusInput)
                }

                HorizontalDivider {
                    visible: (root._full && !root._contained) || root._connected
                    anchors.bottom: parent.bottom
                    width: parent.width
                    color: root.colors.dividerColor
                    opacity: scene.p
                }
            }

            SearchSurface {
                id: panel
                objectName: "searchResultsPanel"
                readonly property real space: Math.max(0, scene.height - y - root._insets.height - (root._full ? 0 : scene.spec.verticalPadding))
                readonly property real preferred: Math.max(scene.spec.minResultsHeight, results.item?.implicitHeight ?? 0)
                x: root._full ? root._insets.x : bar.x
                y: bar.y + bar.height + (root._contained ? scene.spec.verticalPadding : root._gap)
                width: root._full ? scene.width - root._insets.x - root._insets.width : bar.width
                height: root._full ? space : Math.min(space, preferred, scene.height * root._maxRatio) * scene.p
                radius: root._connected ? 0 : root._dropdownShape
                baseColor: root._connected ? "transparent" : root.colors.containerColor
                tonalElevation: root._connected ? 0 : root.tonalElevation
                shadowElevation: (root._full || root._connected) ? 0 : root.shadowElevation
                opacity: scene.p

                Loader {
                    id: results
                    LayoutMirroring.enabled: root._bar?.LayoutMirroring.enabled ?? false
                    LayoutMirroring.childrenInherit: true
                    anchors.fill: parent
                    clip: true
                    active: popup.visible
                    sourceComponent: root.content
                    opacity: scene.showing ? 1 : 0
                    Behavior on opacity {
                        SequentialAnimation {
                            PauseAnimation { duration: scene.showing ? scene.spec.contentFadeDelay : 0 }
                            NumberAnimation {
                                duration: scene.spec.contentFadeDuration
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: scene.showing ? Appearance.curves.standardAccel : Appearance.curves.standardDecel
                            }
                        }
                    }
                }
            }
        }
    }
}
