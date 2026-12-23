pragma ComponentBehavior: Bound
import QtQuick
import QtTest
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
            LayoutMirroring.enabled: rtl
            M.IconButton { objectName: "one"; text: "Undo"; iconName: "undo"; variant: "standard"; onClicked: ++bar.clicks }
            M.IconButton { objectName: "two"; text: "Bold"; iconName: "format_bold"; variant: "tonal"; checkable: true }
            M.IconButton { objectName: "three"; text: "More"; iconName: "more_vert"; variant: "standard" }
        }
    }
    Component {
        id: vertical
        M.VerticalFloatingToolbar {
            x: 48; y: 80; expanded: true
            M.IconButton { objectName: "one"; text: "Undo"; iconName: "undo"; variant: "standard" }
            M.IconButton { objectName: "two"; text: "Redo"; iconName: "redo"; variant: "standard" }
        }
    }
    Component {
        id: docked
        M.FlexibleBottomAppBar {
            x: 16; y: 440; width: 500
            property bool rtl: false
            LayoutMirroring.enabled: rtl
            M.IconButton { objectName: "one"; text: "Undo"; iconName: "undo"; variant: "standard" }
            M.IconButton { objectName: "two"; text: "Redo"; iconName: "redo"; variant: "standard" }
            M.IconButton { objectName: "three"; text: "More"; iconName: "more_vert"; variant: "standard" }
        }
    }
    Component {
        id: combined
        M.HorizontalFloatingToolbar {
            id: bar
            x: 48; y: 80; expanded: true
            property int clicks: 0
            property bool rtl: false
            LayoutMirroring.enabled: rtl
            floatingActionButton: M.FloatingToolbarDefaults.StandardFloatingActionButton {
                Accessible.name: "Create"
                onClick: () => ++bar.clicks
                content: MaterialSymbol { text: "add" }
            }
            M.IconButton { objectName: "one"; text: "Undo"; iconName: "undo"; variant: "standard" }
            M.IconButton { objectName: "two"; text: "Redo"; iconName: "redo"; variant: "standard" }
        }
    }
    Component {
        id: ends
        M.HorizontalFloatingToolbar {
            x: 48; y: 80; expanded: true
            leadingContent: Row { M.IconButton { objectName: "lead"; text: "Undo"; iconName: "undo"; variant: "standard" } }
            trailingContent: Row { M.IconButton { objectName: "tail"; text: "More"; iconName: "more_vert"; variant: "standard" } }
            M.IconButton { objectName: "one"; text: "Add"; iconName: "add" }
        }
    }
    Component {
        id: verticalCombined
        M.VerticalFloatingToolbar {
            x: 48; y: 80; expanded: true
            floatingActionButton: M.FloatingToolbarDefaults.VibrantFloatingActionButton {
                Accessible.name: "Create"; onClick: () => {}
                content: MaterialSymbol { text: "add" }
            }
            M.IconButton { objectName: "one"; text: "Undo"; iconName: "undo"; variant: "standard" }
            M.IconButton { objectName: "two"; text: "Redo"; iconName: "redo"; variant: "standard" }
        }
    }
    Component {
        id: repeated
        M.FlexibleBottomAppBar {
            x: 30; y: 180; width: 500
            property int count: 3
            M.IconButton { objectName: "first"; text: "First"; iconName: "play_arrow"; variant: "standard" }
            Repeater {
                model: parent.parent.count
                M.IconButton { required property int index; objectName: "generated"+index; text: "Repeat "+index; iconName: "add"; variant: "standard" }
            }
            M.IconButton { objectName: "last"; text: "Last"; iconName: "more_vert"; variant: "standard" }
        }
    }
    Component { id: floatScroll; M.FloatingToolbarDefaults.ExitAlwaysScrollBehavior { exitDirection: M.FloatingToolbarExitDirection.Bottom } }
    Component { id: bottomScroll; M.BottomAppBarDefaults.ExitAlwaysScrollBehavior {} }
    Component { id: newState; M.FloatingToolbarState { initialOffsetLimit: -100; initialOffset: -20 } }
    Component { id: expansion; M.FloatingToolbarDefaults.VerticalNestedScroll { expanded: true } }
    Flickable { id: view; x: 620; width: 170; height: 400; contentHeight: 1800; flickDeceleration: 1000 }
    M.Button { id: outside; x: 500; y: 500; text: "Outside" }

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
            compare(get(d, "two").x - get(d, "one").x, 80);
        }
        function test_dynamicContentAndTextInput() {
            const h=make(horizontal),before=h.width;
            const one=get(h,"one"),three=get(h,"three");
            three.visible=false;compare(h.width,before-52);
            three.visible=true;compare(h.width,before);
            const custom=Qt.createQmlObject('import QtQuick; import MD3E.Components as M; M.Button { text: "Custom"; variant: "text" }',h.content[0].parent);
            tryVerify(()=>h.width>before);
            compare(custom.contentColor,Theme.colors.onSurfaceVariant);
            h.colors=M.FloatingToolbarDefaults.vibrantFloatingToolbarColors();
            compare(custom.contentColor,Theme.colors.onPrimaryContainer);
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
            verify(get(d, "one").mapToItem(d, 0, 0).x > get(d, "two").mapToItem(d, 0, 0).x);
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
            const h = make(horizontal), one=get(h,"one"), toggle=get(h,"two");
            compare(get(h,"toolbarSurface").color, Theme.colors.surfaceContainer);
            compare(one.contentColor,Theme.colors.onSurfaceVariant);
            toggle.checked=true;
            tryCompare(toggle,"containerColor",Theme.colors.secondaryContainer);
            tryCompare(toggle,"contentColor",Theme.colors.onSecondaryContainer);
            h.colors=M.FloatingToolbarDefaults.vibrantFloatingToolbarColors();
            compare(get(h,"toolbarSurface").color,Theme.colors.primaryContainer);
            compare(one.contentColor,Theme.colors.onPrimaryContainer);
            compare(toggle.containerColor,Theme.colors.surfaceContainer);
            compare(toggle.contentColor,Theme.colors.onSurface);
            compare(toggle.effectiveRadius,20);
            one.contentColor="red";
            h.colors=M.FloatingToolbarDefaults.standardFloatingToolbarColors();
            compare(one.contentColor,"#ff0000");
            const copy=h.colors.copy({fabContainerColor:"blue"});compare(copy.fabContainerColor,"#0000ff");compare(h.colors.fabContainerColor,Theme.colors.secondaryContainer);copy.destroy();
            h.enabled=false;verify(!one.enabled);
            compare(one.effectiveContentColor.a,Appearance.iconButton.disabledContentOpacity);
            h.enabled=true;verify(one.enabled);compare(one.contentColor,"#ff0000");
        }
        function test_keyboardAndPointer() {
            const h=make(horizontal),a=get(h,"one"),b=get(h,"two");
            mouseClick(a);compare(h.clicks,1);verify(!a.visualFocus);
            a.forceActiveFocus(Qt.TabFocusReason);a.focusReason=Qt.TabFocusReason;verify(a.visualFocus);
            keyClick(Qt.Key_Right);verify(b.activeFocus);
            keyClick(Qt.Key_Space);verify(b.checked);
            keyClick(Qt.Key_Left);verify(a.activeFocus);
            keyClick(Qt.Key_Return);compare(h.clicks,2);
            keyClick(Qt.Key_Tab);verify(b.activeFocus);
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
        function test_fabCollapse() {
            const h=make(combined),one=get(h,"one"),slot=get(h,"toolbarFab"),fab=slot.item;
            compare(h.width,180);compare(h.height,80);compare(fab.width,56);compare(fab.shape,16);
            compare(fab.containerColor,Theme.colors.secondaryContainer);
            one.forceActiveFocus(Qt.TabFocusReason);
            h.expanded=false;tryCompare(fab,"width",80);compare(fab.shape,20);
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
            behavior.snapAnimationSpec=null;view.contentY-=30;compare(behavior.state.offset,behavior.state.offsetLimit+30);
        }
        function test_focusExitAndRestore() {
            const behavior=make(floatScroll,{flickable:view}),h=make(horizontal,{scrollBehavior:behavior});
            const one=get(h,"one");one.forceActiveFocus(Qt.TabFocusReason);
            view.contentY=80;wait(20);verify(!one.activeFocus);verify(!one.enabled);
            view.contentY=0;verify(one.enabled);verify(!one.activeFocus);
            one.forceActiveFocus(Qt.TabFocusReason);keyClick(Qt.Key_Right);verify(get(h,"two").activeFocus);
            h.visible=false;verify(!one.enabled);h.visible=true;verify(one.enabled);
        }
        function test_scrollAndResize() {
            const scroll=make(floatScroll,{flickable:view});
            const h=make(horizontal,{scrollBehavior:scroll});
            compare(scroll.state.offsetLimit,-(scene.height-h.y));
            view.contentY=60;compare(scroll.state.offset,-60);
            compare(h.mapToItem(scene,0,0).y,h.y+60);
            verify(!get(h,"one").enabled);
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
            const h=make(repeated),first=get(h,"first"),last=get(h,"last");
            function check(){
                const children=get(h,"toolbarContent")._items;
                compare(first.x,0);compare(last.x,420);
                let previous=-1;
                for(const child of children) {
                    compare(child.width,48);compare(child.height,48);compare(child.y,8);
                    verify(child.x>previous);previous=child.x;
                }
            }
            check();h.count=5;wait(0);check();h.count=1;wait(0);check();
            h.visible=false;h.count=4;wait(0);h.visible=true;wait(0);check();
            h.count=0;wait(0);check();h.count=3;wait(0);check();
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
        function test_render_data() { return [{tag:"light"},{tag:"dark"}]; }
        function test_render(data) {
            Theme.setThemeMode(data.tag);
            const h=make(combined),bar=get(h,"toolbarSurface"),slot=get(h,"toolbarFab"),fab=slot.item;
            wait(200);
            const p=bar.mapToItem(scene,bar.width/2,bar.height+3);
            const q=fab.mapToItem(scene,fab.width/2,fab.height+2);
            let image=grabImage(scene);
            verify(image.pixel(p.x,p.y)!==scene.color,"toolbar shadow");verify(image.pixel(q.x,q.y)!==scene.color,"FAB shadow");
            mouseMove(fab);wait(220);compare(fab._elevation,3);compare(get(h,"toolbarShadow").targetElevation,6);
            h.expandedShadowElevation=0;mouseMove(scene,2,2);wait(220);
            image=grabImage(scene);compare(image.pixel(p.x,p.y),scene.color);verify(image.pixel(q.x,q.y)!==scene.color,"independent FAB shadow");
        }
    }
}
