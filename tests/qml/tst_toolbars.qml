pragma ComponentBehavior: Bound
import QtQuick
import QtTest
import "../support"
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme
import MD3E.Icons

Rectangle {
    id: scene
    width: 800; height: 620
    color: Theme.colors.surface
    Component {
        id: horizontal
        M.HorizontalFloatingToolbar {
            id: bar
            x: 48; y: 80; expanded: true
            property bool rtl: false
            property int clicks: 0
            property bool boldChecked: false
            LayoutMirroring.enabled: rtl
            M.IconButton { objectName: "one"; Accessible.name: "Undo"; onClick: () => ++bar.clicks; MaterialSymbol { text: "undo" } }
            M.FilledTonalIconToggleButton { objectName: "two"; Accessible.name: "Bold"; checked: bar.boldChecked; onCheckedChange: v => bar.boldChecked = v; shapes: M.IconButtonDefaults.toggleableShapes(); MaterialSymbol { text: "format_bold" } }
            M.IconButton { objectName: "three"; Accessible.name: "More"; onClick: () => {}; MaterialSymbol { text: "more_vert" } }
        }
    }
    Component {
        id: movableActions
        Row {
            M.TextButton { objectName: "textAction"; onClick: () => {}; Text { text: "Action" } }
            M.IconButton {
                objectName: "iconAction"; onClick: () => {}; Accessible.name: "Icon"
                Rectangle { objectName: "ink"; width: 12; height: 12; color: parent.contentColor }
            }
            M.FilledTonalIconToggleButton {
                objectName: "toggleAction"; checked: true; onCheckedChange: () => {}; Accessible.name: "Toggle"
                Rectangle { objectName: "toggleInk"; width: 12; height: 12; color: parent.contentColor }
            }
        }
    }
    Component {
        id: vertical
        M.VerticalFloatingToolbar {
            x: 48; y: 80; expanded: true
            M.IconButton { objectName: "one"; Accessible.name: "Undo"; onClick: () => {}; MaterialSymbol { text: "undo" } }
            M.IconButton { objectName: "two"; Accessible.name: "Redo"; onClick: () => {}; MaterialSymbol { text: "redo" } }
        }
    }
    Component {
        id: docked
        M.FlexibleBottomAppBar {
            x: 16; y: 440; width: 500
            property bool rtl: false
            LayoutMirroring.enabled: rtl
            M.IconButton { objectName: "one"; Accessible.name: "Undo"; onClick: () => {}; MaterialSymbol { text: "undo" } }
            M.IconButton { objectName: "two"; Accessible.name: "Redo"; onClick: () => {}; MaterialSymbol { text: "redo" } }
            M.IconButton { objectName: "three"; Accessible.name: "More"; onClick: () => {}; MaterialSymbol { text: "more_vert" } }
        }
    }
    Component {
        id: combined
        M.HorizontalFloatingToolbar {
            id: withFab
            x: 48; y: 80; expanded: true
            property int clicks: 0
            property bool rtl: false
            LayoutMirroring.enabled: rtl
            floatingActionButton: M.FloatingToolbarStandardFloatingActionButton {
                Accessible.name: "Create"
                onClick: () => ++withFab.clicks
                content: MaterialSymbol { text: "add" }
            }
            M.IconButton { objectName: "one"; Accessible.name: "Undo"; onClick: () => {}; MaterialSymbol { text: "undo" } }
            M.IconButton { objectName: "two"; Accessible.name: "Redo"; onClick: () => {}; MaterialSymbol { text: "redo" } }
        }
    }
    Component {
        id: ends
        M.HorizontalFloatingToolbar {
            x: 48; y: 80; expanded: true
            leadingContent: Row { M.IconButton { objectName: "lead"; Accessible.name: "Undo"; onClick: () => {}; MaterialSymbol { text: "undo" } } }
            trailingContent: Row { M.IconButton { objectName: "tail"; Accessible.name: "More"; onClick: () => {}; MaterialSymbol { text: "more_vert" } } }
            M.IconButton { objectName: "one"; Accessible.name: "Add"; onClick: () => {}; MaterialSymbol { text: "add" } }
        }
    }
    Component {
        id: verticalCombined
        M.VerticalFloatingToolbar {
            x: 48; y: 80; expanded: true
            floatingActionButton: M.FloatingToolbarVibrantFloatingActionButton {
                Accessible.name: "Create"; onClick: () => {}
                content: MaterialSymbol { text: "add" }
            }
            M.IconButton { objectName: "one"; Accessible.name: "Undo"; onClick: () => {}; MaterialSymbol { text: "undo" } }
            M.IconButton { objectName: "two"; Accessible.name: "Redo"; onClick: () => {}; MaterialSymbol { text: "redo" } }
        }
    }
    Component {
        id: repeated
        M.FlexibleBottomAppBar {
            id: repeatedBar
            x: 30; y: 180; width: 500
            property int count: 3
            M.IconButton { objectName: "first"; Accessible.name: "First"; onClick: () => {}; MaterialSymbol { text: "play_arrow" } }
            Repeater {
                objectName: "repeatedActions"
                model: repeatedBar.count
                M.IconButton { required property int index; objectName: "generated"+index; Accessible.name: "Repeat "+index; onClick: () => {}; MaterialSymbol { text: "add" } }
            }
            M.IconButton { objectName: "last"; Accessible.name: "Last"; onClick: () => {}; MaterialSymbol { text: "more_vert" } }
        }
    }
    Component {
        id: editorBar
        M.HorizontalFloatingToolbar {
            expanded: true
            x: 30; y: 60
            floatingActionButton: M.FloatingToolbarStandardFloatingActionButton {
                onClick: () => {}
                Accessible.name: "Add"
                content: Item {
                    readonly property color color: "red"
                    readonly property real iconSize: 12
                }
            }
            M.TextField {
                objectName: "field"
                state: QtObject { property string text: "abc" }
            }
        }
    }
    Component {
        id: variableList
        ListView {
            width: 240; height: 150
            model: 500
            cacheBuffer: 0
            delegate: Item {
                required property int index
                width: 240; height: 10 + (index % 4) * 5
            }
        }
    }
    Component {
        id: toolbarSpec
        QtObject {
            property int start: 21
            property int end: 11
            property int spacing: 13
        }
    }
    Component { id: floatScroll; M.FloatingToolbarExitAlwaysScrollBehavior { exitDirection: M.FloatingToolbarExitDirection.Bottom } }
    Component { id: bottomScroll; M.BottomAppBarScrollBehavior {} }
    Component { id: newState; M.FloatingToolbarState { initialOffsetLimit: -100; initialOffset: -20 } }
    Component { id: expansion; M.FloatingToolbarVerticalNestedScroll { expanded: true } }
    Flickable { id: view; x: 620; width: 170; height: 400; contentHeight: 1800; flickDeceleration: 1000 }
    M.Button { id: outside; x: 500; y: 500; onClick: () => {}; Text { text: "Outside" } }

    WindowCapture { id: capture }

    TestCase {
        name: "Toolbars"
        when: windowShown
        function make(factory, props = {}) {
            const item = createTemporaryObject(factory, scene, props);
            verify(!!item);
            return item;
        }
        function get(item, name) { const part = findChild(item, name); verify(!!part, name); return part; }
        function init() { view.cancelFlick(); view.contentY = 0; mouseMove(scene, 2, 2); outside.forceActiveFocus(Qt.OtherFocusReason); }
        function cleanup() { Theme.reset(); }
        function test_destroyedToolbarSpecs() {
            const h = make(horizontal), d = make(docked), spec = make(toolbarSpec);
            h.contentPadding = spec;
            d.contentPadding = spec;
            d.horizontalArrangement = spec;
            const one = get(d, "one"), two = get(d, "two");
            compare(get(h, "one").mapToItem(h, 0, 0).x, 21);
            compare(one.mapToItem(d, 0, 0).x, 21);
            compare(two.x - one.x, one.width + 13);
            spec.destroy();
            tryCompare(h, "contentPadding", null);
            compare(d.contentPadding, null);
            compare(d.horizontalArrangement, null);
            compare(get(h, "one").mapToItem(h, 0, 0).x, 0);
            compare(one.mapToItem(d, 0, 0).x, 0);
            compare(two.x - one.x, one.width);
            h.expanded = false;
            d.width = 450;
            d.horizontalArrangement = "spaceBetween";
            compare(get(d, "three").x + get(d, "three").width, d.width);
        }
        function test_geometry() {
            const h = make(horizontal), v = make(vertical), d = make(docked);
            compare(h.height, 64); compare(h.width, 168);
            compare(v.width, 64); compare(v.height, 116); compare(d.height, 64);
            const one = get(h, "one"), two = get(h, "two"), three = get(h, "three");
            compare(two.x - one.x, 52); compare(three.x - two.x, 52);
            compare(one.mapToItem(h, 0, 0), Qt.point(8, 8));
            const last = get(d, "three"); compare(get(d, "one").mapToItem(d, 0, 0).x, 16);
            compare(last.mapToItem(d, last.width, 0).x, d.width - 16);
            d.horizontalArrangement = M.BottomAppBarDefaults.flexibleFixedHorizontalArrangement;
            tryVerify(() => get(d, "two").x - get(d, "one").x === 80);
            compare(get(d, "one").mapToItem(d, 0, 0).x, 146);
            d.horizontalArrangement = "spaceAround";
            tryVerify(() => get(d, "one").mapToItem(d, 0, 0).x === 70);
            d.horizontalArrangement = "spaceEvenly";
            tryVerify(() => get(d, "one").mapToItem(d, 0, 0).x === 97);
        }
        function test_paletteReparent_data() { return [{tag: "light"}, {tag: "dark"}]; }
        function test_paletteReparent(data) {
            Theme.setThemeMode(data.tag);
            const bar = make(horizontal, { colors: M.FloatingToolbarDefaults.vibrantFloatingToolbarColors() });
            const row = make(movableActions);
            const text = get(row, "textAction"), icon = get(row, "iconAction"), toggle = get(row, "toggleAction");
            const ink = get(row, "ink"), toggleInk = get(row, "toggleInk");
            function check(textColor, iconColor, toggleColor) {
                compare(text._resolvedContentColor, textColor);
                compare(icon._resolvedContentColor, iconColor);
                compare(toggle._resolvedContentColor, toggleColor);
                tryVerify(() => {
                    const image = grabImage(capture);
                    function center(item) {
                        return capture.pixel(image, item, item.width / 2, item.height / 2);
                    }
                    return Qt.colorEqual(center(ink), iconColor) && Qt.colorEqual(center(toggleInk), toggleColor);
                });
            }
            check(text.colors.contentColor, icon.colors.contentColor, toggle.colors.checkedContentColor);
            row.parent = bar.content[0].parent;
            check(Theme.colors.onPrimaryContainer, Theme.colors.onPrimaryContainer, Theme.colors.onSurface);
            icon.colors = M.IconButtonDefaults.iconButtonColors({ contentColor: "red" });
            toggle.colors = M.IconButtonDefaults.filledTonalIconToggleButtonColors({ checkedContentColor: "blue" });
            bar.colors = M.FloatingToolbarDefaults.standardFloatingToolbarColors();
            check(Theme.colors.onSurface, "#ff0000", "#0000ff");
            icon.colors = M.IconButtonDefaults.iconButtonColors();
            toggle.colors = M.IconButtonDefaults.filledTonalIconToggleButtonColors();
            check(Theme.colors.onSurface, Theme.colors.onSurface, Theme.colors.onSecondaryContainer);
            row.parent = scene;
            check(text.colors.contentColor, icon.colors.contentColor, toggle.colors.checkedContentColor);
        }
        function test_dynamicContentAndTextInput() {
            const h=make(horizontal),before=h.width;
            const three=get(h,"three");
            three.visible=false;tryCompare(h,"width",before-52);
            three.visible=true;tryCompare(h,"width",before);
            const custom=Qt.createQmlObject('import QtQuick; import MD3E.Components as M; M.TextButton { onClick: () => {}; Text { text: "Custom" } }',h.content[0].parent);
            tryVerify(()=>h.width>before);
            compare(custom._resolvedContentColor,Theme.colors.onSurface);
            h.colors=M.FloatingToolbarDefaults.vibrantFloatingToolbarColors();
            compare(custom._resolvedContentColor,Theme.colors.onPrimaryContainer);
            custom.destroy();tryCompare(h,"width",before);
            const editor=Qt.createQmlObject('import QtQuick; TextInput { text: "abc"; width: 80; height:48; font.pixelSize:16; activeFocusOnTab:true }',h.content[0].parent);
            wait(20);editor.forceActiveFocus(Qt.TabFocusReason);editor.cursorPosition=2;
            keyClick(Qt.Key_Left);verify(editor.activeFocus);compare(editor.cursorPosition,1);
            editor.destroy();
        }
        function test_dockedInsetsAndHeight() {
            const d = make(docked);
            d.windowInsets = Qt.rect(3, 0, 7, 24);
            compare(d.height, 88);
            compare(get(d, "one").mapToItem(d, 0, 0), Qt.point(19, 8));
            d.expandedHeight = 72; compare(d.height, 96);
            d.expandedHeight = -2; compare(d.height, 88);
            d.expandedHeight = Infinity; compare(d.height, 88);
            d.rtl = true;
            tryVerify(() => get(d, "one").mapToItem(d, 0, 0).x > get(d, "two").mapToItem(d, 0, 0).x);
        }
        function test_crossAxis() {
            const h = make(ends, {contentPadding: {start:8, end:8, top:0, bottom:32}});
            compare(h.height, 80);
            for (const name of ["lead", "one", "tail"])
                compare(get(h, name).mapToItem(h, 0, 0).y, 0);
            const v = make(vertical, {contentPadding: {start:0, end:32, top:8, bottom:8}});
            compare(v.width, 80);
            compare(get(v, "one").mapToItem(v, 0, 0).x, 0);
            v.LayoutMirroring.enabled = true;
            tryVerify(() => get(v, "one").mapToItem(v, 0, 0).x === 32);
            get(h, "lead").containerSize = M.IconButtonDefaults.largeContainerSize();
            tryVerify(() => get(h, "lead").height > 48);
            tryCompare(h, "height", get(h, "lead").height + 32);
            compare(get(h, "lead").mapToItem(h, 0, 0).y, 0);
            get(v, "one").Layout.preferredWidth = 100;
            tryCompare(v, "width", 132);
            compare(get(v, "two").mapToItem(v, 0, 0).x, 58);
        }
        function test_detachedButton() {
            const h = make(horizontal);
            const button = Qt.createQmlObject('import QtQuick; import MD3E.Components as M; M.Button { property alias label: t.text; onClick: () => {}; Text { id: t; text: "A" } }', h.content[0].parent);
            tryVerify(() => button.x > 0);
            button.parent = scene;
            button.label = "A much longer button label outside the toolbar";
            tryCompare(button, "width", button.implicitWidth);
            button.destroy();
        }
        function test_mirroring() {
            const h = make(horizontal, {rtl:true});
            verify(get(h,"one").x > get(h,"two").x);
            const f = make(combined, {y:180, rtl:true});
            const fab = get(f,"toolbarFab"); compare(fab.x,0);
            f.floatingActionButtonPosition=M.FloatingToolbarHorizontalFabPosition.Start;
            compare(fab.x, f.width-fab.width);
        }
        function test_colors_data() { return [{tag:"light"},{tag:"dark"}]; }
        function test_colors(data) {
            Theme.setThemeMode(data.tag);
            const d = make(docked);
            for (const [background, foreground] of [["primary", "onPrimary"], ["error", "onError"],
                    ["tertiaryContainer", "onTertiaryContainer"], ["surfaceContainer", "onSurface"],
                    ["inverseSurface", "inverseOnSurface"], ["surfaceBright", "onSurface"]]) {
                d.containerColor = Theme.colors[background];
                compare(get(d, "one")._resolvedContentColor, Theme.colors[foreground]);
            }
            d.contentColor = "red";
            d.containerColor = Theme.colors.primary;
            compare(get(d, "one")._resolvedContentColor, "#ff0000");
            const h = make(horizontal), one=get(h,"one"), toggle=get(h,"two");
            compare(get(h,"toolbarSurface").color, Theme.colors.surfaceContainer);
            compare(one._resolvedContentColor,Theme.colors.onSurface);
            h.boldChecked=true;
            tryCompare(toggle,"_resolvedContainerColor",Theme.colors.secondaryContainer);
            tryCompare(toggle,"_resolvedContentColor",Theme.colors.onSecondaryContainer);
            h.colors=M.FloatingToolbarDefaults.vibrantFloatingToolbarColors();
            compare(get(h,"toolbarSurface").color,Theme.colors.primaryContainer);
            compare(one._resolvedContentColor,Theme.colors.onPrimaryContainer);
            compare(toggle._resolvedContainerColor,Theme.colors.surfaceContainer);
            compare(toggle._resolvedContentColor,Theme.colors.onSurface);
            tryCompare(toggle.background, "topLeftRadius", M.IconButtonDefaults.smallSquareShape);
            one.colors = M.IconButtonDefaults.iconButtonColors({contentColor:"red"});
            h.colors=M.FloatingToolbarDefaults.standardFloatingToolbarColors();
            compare(one._resolvedContentColor,"#ff0000");
            const copy=h.colors.copy({fabContainerColor:"blue"});compare(copy.fabContainerColor,"#0000ff");compare(h.colors.fabContainerColor,Theme.colors.primaryContainer);copy.destroy();
            h.enabled=false;verify(!one.enabled);
            fuzzyCompare(one._resolvedContentColor.a,Appearance.iconButton.disabledContentOpacity, 0.01);
            h.enabled=true;verify(one.enabled);compare(one._resolvedContentColor,"#ff0000");
        }
        function test_keyboardAndPointer() {
            const h=make(horizontal),a=get(h,"one"),b=get(h,"two"),bIn=get(b,"iconToggleButtonInput");
            mouseClick(a);compare(h.clicks,1);verify(!a.visualFocus);
            a.forceActiveFocus(Qt.TabFocusReason);a.focusReason=Qt.TabFocusReason;verify(a.visualFocus);
            keyClick(Qt.Key_Right);verify(bIn.activeFocus);
            keyClick(Qt.Key_Space);verify(b.checked);
            keyClick(Qt.Key_Left);verify(a.activeFocus);
            keyClick(Qt.Key_Return);compare(h.clicks,2);
            keyClick(Qt.Key_Tab);verify(bIn.activeFocus);
            h.enabled=false;verify(!a.enabled&&!b.enabled);
            h.enabled=true;mouseClick(a);compare(h.clicks,3);verify(!a.visualFocus);
        }
        function test_noFabCollapse() {
            const h=make(ends),lead=get(h,"lead"),main=get(h,"one"),tail=get(h,"tail");
            compare(h.width,168);lead.forceActiveFocus(Qt.TabFocusReason);
            h.expanded=false;
            tryCompare(h,"width",64);
            verify(!lead.enabled&&!tail.enabled);verify(main.enabled);
            verify(main.activeFocus);verify(main.visualFocus);
            h.expanded=true;tryCompare(h,"width",168);verify(lead.enabled&&tail.enabled);
        }
        function test_expansionHitTargets() {
            const h = make(ends, {expanded:false});
            const main = get(h, "one"), tail = get(h, "tail"), lead = get(h, "lead");
            let mainClicks = 0, otherClicks = 0;
            main.clicked.connect(() => ++mainClicks);
            for (const action of [lead, tail]) action.clicked.connect(() => ++otherClicks);
            h.expanded = true;
            compare(h._progress, 0);
            mouseClick(main);
            compare(mainClicks, 1);
            verify(!tail.enabled && !lead.enabled && tail.Accessible.ignored);
            tryVerify(() => h._progress > 0 && h._progress < 1);
            const touch = touchEvent(main);
            touch.press(0, main, 24, 24).commit();
            touch.release(0, main, 24, 24).commit();
            tryCompare(main, "pressed", false);
            compare(mainClicks, 2);
            h.expanded = false;
            h.expanded = true;
            mouseClick(main);
            compare(mainClicks, 3);
            compare(otherClicks, 0);
            tryCompare(h, "_progress", 1);
            mouseClick(tail);
            compare(otherClicks, 1);
        }
        function test_animationOverloads() {
            const custom = Appearance.animation.expressiveEffects;
            const h = make(ends, {animationSpec:custom});
            const f = make(combined, {animationSpec:custom});
            compare(h._motion, M.FloatingToolbarDefaults.animationSpec());
            compare(f._motion, custom);
            const behavior = make(floatScroll);
            ignoreWarning(/FloatingToolbarScrollBehavior.snapAnimationSpec must not be null/);
            behavior.snapAnimationSpec = null;
            compare(behavior.snapAnimationSpec, Appearance.animation.expressiveEffects);
        }
        function test_editorFocus_data() { return [{tag:"single", single:true}, {tag:"multi", single:false}]; }
        function test_editorFocus(data) {
            const h = make(editorBar);
            const fab = get(h, "toolbarFab").item;
            compare(fab.contentItem.item.color, "#ff0000");
            compare(fab.contentItem.item.iconSize, 12);
            if (data.single) get(h, "field").lineLimits = M.TextFieldLineLimits.SingleLine;
            const editor = get(h, "fieldEditor");
            editor.forceActiveFocus(Qt.TabFocusReason);
            editor.cursorPosition = 2;
            keyClick(Qt.Key_Left);
            compare(editor.cursorPosition, 1);
            h.expanded = false;
            tryCompare(fab, "activeFocus", true);
            verify(fab.visualFocus);
            h.expanded = true;
            tryCompare(h, "_progress", 1);
            mouseClick(editor);
            verify(editor.activeFocus);
            h.expanded = false;
            tryCompare(fab, "activeFocus", true);
            verify(!fab.visualFocus);
        }
        function test_fabFirstTabOrder() {
            for (const factory of [combined, verticalCombined]) {
                const h = make(factory);
                h.floatingActionButtonPosition = factory === combined
                    ? M.FloatingToolbarHorizontalFabPosition.Start : M.FloatingToolbarVerticalFabPosition.Top;
                const fab = get(h, "toolbarFab").item, first = get(h, "one"), last = get(h, "two");
                mouseClick(fab);
                if (factory === combined) compare(h.clicks, 1);
                compare(fab.nextItemInFocusChain(true), first);
                compare(first.nextItemInFocusChain(false), fab);
                fab.forceActiveFocus(Qt.TabFocusReason);
                keyClick(Qt.Key_Tab); verify(first.activeFocus);
                keyClick(Qt.Key_Tab); verify(last.activeFocus);
                keyClick(Qt.Key_Backtab); verify(first.activeFocus);
                keyClick(Qt.Key_Backtab); verify(fab.activeFocus);
                h.floatingActionButtonPosition = factory === combined
                    ? M.FloatingToolbarHorizontalFabPosition.End : M.FloatingToolbarVerticalFabPosition.Bottom;
                compare(last.nextItemInFocusChain(true), fab);
                compare(fab.nextItemInFocusChain(false), last);
                h.visible = false;
            }
        }
        function test_reparentHiddenControls() {
            const h = make(horizontal), row = make(movableActions);
            const action = get(row, "textAction");
            row.parent = h.content[0].parent;
            verify(!action.Accessible.ignored);
            for (let i = 0; i < 3; ++i) {
                h.visible = false;
                verify(action.Accessible.ignored);
                h.visible = true;
                verify(!action.Accessible.ignored);
            }
            h.visible = false;
            row.parent = scene;
            verify(action.visible && action.enabled);
            verify(!action.Accessible.ignored);
        }
        function test_customFocus() {
            const h = make(combined);
            const custom = Qt.createQmlObject('import QtQuick; Item { implicitWidth:48; implicitHeight:48; activeFocusOnTab:true; Accessible.name:"Custom" }', h.content[0].parent);
            get(h, "two").forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Right);
            verify(custom.activeFocus);
            h.expanded = false;
            tryCompare(get(h, "toolbarFab").item, "activeFocus", true);
            verify(get(h, "toolbarFab").item.visualFocus);
            verify(custom.Accessible.ignored);
            h.expanded = true;
            tryCompare(h, "_progress", 1);
            verify(!custom.Accessible.ignored);
        }
        function test_fabCollapse() {
            const h=make(combined),one=get(h,"one"),slot=get(h,"toolbarFab"),fab=slot.item;
            compare(h.width,180);compare(h.height,80);compare(fab.width,56);compare(fab.shape,16);
            compare(fab.containerColor,Theme.colors.primaryContainer);
            h.colors = M.FloatingToolbarDefaults.vibrantFloatingToolbarColors();
            compare(fab.containerColor,Theme.colors.primaryContainer);
            compare(fab.contentItem.item.iconSize, 24);
            one.forceActiveFocus(Qt.TabFocusReason);
            h.expanded=false;
            tryVerify(() => fab.width > 56 && fab.width < 80);
            compare(get(h, "toolbarFabSurface").topLeftRadius, fab.shape);
            compare(get(h, "toolbarFabShadow").leftCorner, fab.shape);
            tryCompare(fab,"width",80);compare(fab.shape,20);
            compare(fab.contentItem.item.iconSize, 28);
            verify(!one.enabled);verify(fab.enabled&&fab.activeFocus&&fab.visualFocus);
            keyClick(Qt.Key_Return);compare(h.clicks,1);
            h.expanded=true;tryCompare(fab,"width",56);verify(one.enabled);verify(fab.activeFocus);
            mouseClick(one);h.expanded=false;tryCompare(fab,"width",80);
            verify(fab.activeFocus&&!fab.visualFocus);
            h.expanded=true;wait(30);h.expanded=false;wait(30);h.expanded=true;
            tryCompare(h,"_progress",1);compare(fab.width,56);compare(get(h,"toolbarSurface").width,116);
        }
        function test_verticalFabAndOverrides() {
            const h=make(verticalCombined),slot=get(h,"toolbarFab"),fab=slot.item;
            compare(h.width,80);compare(h.height,180);compare(slot.y,h.height-slot.height);
            compare(get(h,"toolbarSurface").width,64);
            compare(fab.containerColor,Theme.colors.tertiaryContainer);
            compare(fab.contentColor,Theme.colors.onTertiaryContainer);
            h.floatingActionButtonPosition=M.FloatingToolbarVerticalFabPosition.Top;
            compare(slot.y,0);compare(get(h,"toolbarSurface").y,64);
            fab.containerColor="red";h.colors=M.FloatingToolbarDefaults.vibrantFloatingToolbarColors();
            compare(fab.containerColor,"#ff0000");compare(fab.contentColor,Theme.colors.onTertiaryContainer);
            h.expanded=false;tryCompare(h,"_progress",0);compare(slot.height,80);
            compare(get(h,"toolbarSurface").height,0);compare(get(h,"toolbarSurface").opacity,0);
            verify(fab.enabled);verify(!get(h,"one").enabled);
        }
        function test_snapAndNativeFlick() {
            const behavior=make(floatScroll,{flickable:view}),h=make(horizontal,{scrollBehavior:behavior});
            view.flick(0,-360);verify(view.flicking);
            tryCompare(view,"moving",false);tryCompare(behavior.state,"offset",0);
            verify(view.contentY>0&&view.contentY<100);
            view.contentY=500;view.flick(0,-240);tryCompare(view,"moving",false);
            tryCompare(behavior.state,"offset",behavior.state.offsetLimit);
            behavior.snapAnimationSpec=Appearance.animation.expressiveFastSpatial;
            view.contentY-=30;compare(behavior.state.offset,behavior.state.offsetLimit+30);
        }
        function test_shortFlick() {
            const scroll = make(floatScroll, {flickable:view});
            const h = make(horizontal, {scrollBehavior:scroll});
            const action = get(h, "one");
            view.flick(0, -65);
            tryCompare(view, "moving", false);
            verify(view.contentY > 0 && view.contentY < -scroll.state.offsetLimit / 100);
            tryCompare(scroll.state, "offset", 0);
            verify(action.enabled);
            mouseClick(action);
            compare(h.clicks, 1);
            const bottom = make(bottomScroll, {snapAnimationSpec:null});
            const dock = make(docked, {scrollBehavior:bottom});
            bottom.state.heightOffset = -1;
            verify(get(dock, "one").enabled);
            bottom.state.heightOffset = -64;
            verify(!get(dock, "one").enabled);
        }
        function test_focusExitAndRestore() {
            const behavior = make(floatScroll, {flickable:view});
            const h = make(horizontal, {scrollBehavior:behavior, y:scene.height - 80});
            const one=get(h,"one");one.forceActiveFocus(Qt.TabFocusReason);
            view.contentY = 1;
            verify(one.enabled && one.activeFocus);
            view.contentY=80;wait(20);verify(!one.activeFocus);verify(!one.enabled);
            view.contentY=0;verify(one.enabled);verify(!one.activeFocus);
            one.forceActiveFocus(Qt.TabFocusReason);keyClick(Qt.Key_Right);verify(get(get(h,"two"),"iconToggleButtonInput").activeFocus);
            h.visible=false;verify(!one.enabled);h.visible=true;verify(one.enabled);
        }
        function test_scrollAndResize() {
            const scroll=make(floatScroll,{flickable:view});
            const h=make(horizontal,{scrollBehavior:scroll});
            compare(scroll.state.offsetLimit,-(scene.height-h.y));
            view.contentY=60;compare(scroll.state.offset,-60);
            compare(h.mapToItem(scene,0,0).y,h.y+60);
            verify(get(h,"one").enabled); // The entire toolbar is still inside the viewport.
            view.contentY=30;compare(scroll.state.offset,-30);
            h.y=120;compare(scroll.state.offsetLimit,-500);compare(scroll.state.offset,-30/540*500);
            view.contentY=0;compare(scroll.state.offset,0);verify(get(h,"one").enabled);
            const old=scroll.state;
            const replacement=make(newState);
            scroll.state=replacement;view.contentY=80;compare(replacement.offset,-80);compare(old.offset,0);
            scroll.canScroll=false;view.contentY=100;compare(scroll.state.offset,-80);
            scroll.canScroll=true;compare(scroll.state.offset,-100);
        }
        function test_exitDirections() {
            const h=make(horizontal),scroll=make(floatScroll);h.scrollBehavior=scroll;
            for(const direction of [M.FloatingToolbarExitDirection.Bottom,M.FloatingToolbarExitDirection.Top,M.FloatingToolbarExitDirection.Start,M.FloatingToolbarExitDirection.End]) {
                scroll.exitDirection=direction;scroll.state.offset=-20;
                const p=h.mapToItem(scene,0,0);
                if(direction===M.FloatingToolbarExitDirection.Bottom)compare(p.y,h.y+20);
                if(direction===M.FloatingToolbarExitDirection.Top)compare(p.y,h.y-20);
                if(direction===M.FloatingToolbarExitDirection.Start)compare(p.x,h.x-20);
                if(direction===M.FloatingToolbarExitDirection.End)compare(p.x,h.x+20);
            }
            h.rtl=true;scroll.exitDirection=M.FloatingToolbarExitDirection.Start;scroll.state.offset=-20;
            compare(h.mapToItem(scene,0,0).x,h.x+20);
        }
        function test_repeaterGeometry() {
            const h = make(repeated), first = get(h, "first"), last = get(h, "last");
            const actions = get(h, "repeatedActions");
            for (const count of [3, 5, 1, 4, 0, 3]) {
                if (count === 4) h.visible = false;
                h.count = count;
                h.visible = true;
                compare(actions.count, count);
                const expected = [first];
                for (let i = 0; i < count; ++i) expected.push(get(h, "generated" + i));
                expected.push(last);
                tryVerify(() => expected.every((item, i) => Math.abs(item.x - i * 420 / (count + 1)) < 1));
                compare(last.x, 420);
                first.forceActiveFocus(Qt.TabFocusReason);
                for (let i = 1; i < expected.length; ++i) {
                    const child = expected[i];
                    compare(child.width, 48); compare(child.height, 48); compare(child.y, 8);
                    compare(expected[i - 1].nextItemInFocusChain(true), child);
                    keyClick(Qt.Key_Right);
                    verify(child.activeFocus, child.objectName);
                }
            }
        }
        function test_dragAndDisabledMotion() {
            const behavior=make(bottomScroll,{flickable:view}),bar=make(docked,{scrollBehavior:behavior});
            mouseDrag(bar,230,4,0,46,Qt.LeftButton);
            tryCompare(bar,"height",0);compare(view.contentY,0);
            behavior.state.heightOffset=0;
            const scroll=make(floatScroll,{flickable:view,exitDirection:M.FloatingToolbarExitDirection.Top}),h=make(horizontal,{scrollBehavior:scroll});
            mouseDrag(h,100,3,0,-40,Qt.LeftButton);
            tryCompare(scroll.state,"offset",0);compare(view.contentY,0);
            const f=make(combined,{y:200});
            f.expanded=false;wait(30);f.enabled=false;f.expanded=true;
            compare(f._progress,1);f.enabled=true;compare(f._progress,1);
            verify(get(f,"one").enabled);
        }
        function test_dockedScroll() {
            const scroll=make(bottomScroll,{flickable:view}),bar=make(docked,{scrollBehavior:scroll});
            bar.windowInsets=Qt.rect(0,0,0,24);compare(bar.height,88);
            view.contentY=30;compare(bar.height,58);
            view.contentY=120;compare(bar.height,0);
            view.contentY=90;compare(bar.height,30);
            view.contentY=0;compare(bar.height,88);
            verify(!scroll.isPinned);
        }
        function test_expansionThreshold() {
            const listener=make(expansion,{flickable:view});let expands=0,collapses=0;
            listener.collapse.connect(()=>{++collapses;listener.expanded=false});
            listener.expand.connect(()=>{++expands;listener.expanded=true});
            view.contentY=39;compare(collapses,0);view.contentY=40;compare(collapses,1);
            view.contentY=80;view.contentY=41;compare(expands,0);view.contentY=40;compare(expands,1);
            view.contentY=-20;view.contentY=0;compare(collapses,1);
            listener.flickable=null;view.contentY=300;compare(collapses,1);
            listener.flickable=view;view.contentY=339;compare(collapses,1);view.contentY=340;compare(collapses,2);
        }
        function test_netScroll() {
            const listener = make(expansion, {flickable:view});
            let count = 0;
            listener.collapse.connect(() => ++count);
            view.contentY = 30;
            view.contentY = 26;
            view.contentY = 39;
            compare(count, 0);
            view.contentY = 40;
            compare(count, 1);
            listener.reverseLayout = true;
            view.contentY = 0;
            compare(count, 2);
        }
        function test_variableHeightScroll() {
            const list = make(variableList);
            const listener = make(expansion, {flickable:list});
            let collapses = 0, estimates = 0;
            listener.collapse.connect(() => { ++collapses; listener.expanded = false; });
            list.contentHeightChanged.connect(() => ++estimates);
            for (let i = 1; i <= 22; ++i) {
                list.contentY = i * 10;
                list.forceLayout();
                wait(10);
            }
            verify(estimates > 0);
            compare(collapses, 1);
        }
        function test_render_data() { return [{tag:"light"},{tag:"dark"}]; }
        function test_render(data) {
            Theme.setThemeMode(data.tag);
            const h=make(combined),bar=get(h,"toolbarSurface"),slot=get(h,"toolbarFab"),fab=slot.item;
            fab.focus = false;
            const plain = make(horizontal, { y: 300 });
            compare(h.expandedShadowElevation, 1);
            compare(plain.expandedShadowElevation, 0);
            wait(200);
            const shadow = (image, item) => capture.pixel(image, item, item.width / 2, item.height + 2);
            let image=grabImage(capture);
            verify(shadow(image, bar).toString()!==scene.color.toString(),"toolbar 1dp shadow");
            verify(shadow(image, fab).toString()!==scene.color.toString(),"FAB 3dp shadow");
            mouseMove(fab);wait(220);compare(fab._elevation,6);compare(get(h,"toolbarShadow").targetElevation,1);
            const hover = grabImage(capture);
            compare(shadow(hover, bar),shadow(image, bar));
            verify(shadow(hover, fab).toString() !== shadow(image, fab).toString(), "FAB hover shadow");
            fab.forceActiveFocus(Qt.TabFocusReason);
            tryVerify(() => get(fab, "toolbarFabSurfaceFocus").visible);
            tryCompare(get(fab, "toolbarFabSurfaceState"), "activeState", "focused");
            mousePress(fab);
            verify(fab.pressed && get(fab, "toolbarFabSurfaceRipple").active);
            mouseRelease(fab);
            h.expandedShadowElevation=0;mouseMove(scene,2,2);wait(220);
            image = grabImage(capture);
            compare(shadow(image, bar), scene.color);
            verify(!Qt.colorEqual(shadow(image, fab), scene.color), "independent FAB shadow");
        }
    }
}
