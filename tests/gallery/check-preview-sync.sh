#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
work=$(mktemp -d "$root/gallery-preview/sync test.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
cd "$work"
cp -a "$root/src" "$root/tools" .
mkdir gallery-preview
cp -a "$root/gallery-preview/"{bin,lib,modules,modules.list} gallery-preview/
export LD_LIBRARY_PATH="$work/gallery-preview/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software QT_FORCE_STDERR_LOGGING=1
export QT_IM_MODULE=compose QT_IM_MODULES=compose
qml="$work/gallery-preview/qml"
components="$qml/MD3E/Components"
sync=tools/gallery/sync-preview-qml.sh

expect_error() {
    local message=$1
    shift
    if "$@" >output.log 2>&1 || ! grep -Fq "$message" output.log; then
        printf 'Expected failure containing "%s" from: %s\n' "$message" "$*" >&2
        head -n 25 output.log >&2
        exit 1
    fi
}

runtime_files() {
    find gallery-preview/{bin,lib,modules,modules.list} -type f -print0 | sort -z | xargs -0 sha256sum
}

# Exercise the real executable. Type registration alone doesn't prove the
# application loaded the new page instead of an embedded, cached copy.
launch() {
    if ! timeout 10 tools/run-gallery-preview.sh >output.log 2>&1 || ! grep -Fq "qml: preview=$1" output.log; then
        head -n 25 output.log >&2
        exit 1
    fi
    printf 'Gallery preview: %s\n' "$1"
}

runtime_files > before
"$sync"
cp "$components/qmldir" original
[[ ! -e $components/StateLayer.qml && ! -L $components/StateLayer.qml ]]
grep -Fq 'MD3E.Components/StateLayer 1.0' "$components/md3e_components.qmltypes"
expect_error "Missing Gallery QML in" env MD3E_QML_DIR="$work/missing" timeout 5 gallery-preview/bin/Qt-MD3E-Gallery
[[ -L $qml/QtMD3E/Gallery/Main.qml && ! -e $qml/MD3E/Theme/Appearance.qml ]]
grep -Fq 'MD3E.Theme/Appearance 1.0' "$qml/MD3E/Theme/md3e_theme.qmltypes"
[[ -z $(find "$qml" -xtype l -print -quit) ]]
if grep -r '^prefer ' "$qml" --include=qmldir; then exit 1; fi

# Exercise the startup wallpaper path against a repository fixture, never the
# developer's wallpaper or desktop-generated palette files.
cp tools/gallery/Main.qml main-original
cat > tools/gallery/Main.qml <<'QML'
import QtQuick
import QtQuick.Controls
import MD3E.Theme
ApplicationWindow {
    property string wallpaperSeed: ""
    visible: true
    Component.onCompleted: {
        if (wallpaperSeed.length) Theme.setSeedColor(wallpaperSeed);
        console.log("wallpaper-seed=" + wallpaperSeed + " actual=" + Theme.seedColor.toString());
        Qt.callLater(Qt.quit);
    }
}
QML
printf '{"wallpaper":{"path":"%s"}}\n' "$root/tests/data/mcu_seed_image.png" > wallpaper-config.json
if ! CLAVIS_PERSONALIZATION_CONFIG="$work/wallpaper-config.json" tools/run-gallery-preview.sh >output.log 2>&1 \
    || ! grep -Fq 'wallpaper-seed=#4a672d actual=#4a672d' output.log; then
    head -n 25 output.log >&2
    exit 1
fi
if ! CLAVIS_CONFIG_HOME="$work/no-clavis" env -u CLAVIS_PERSONALIZATION_CONFIG \
    tools/run-gallery-preview.sh >output.log 2>&1 \
    || ! grep -Fq 'wallpaper-seed= actual=#669cb1' output.log; then
    head -n 25 output.log >&2
    exit 1
fi
mv main-original tools/gallery/Main.qml

# Native types must come from the compiled module, not loose component files.
mkdir src/components/PreviewProbe
printf 'import QtQuick\nItem {}\n' > src/components/PreviewProbe/PreviewProbe.qml
expect_error 'unexpected QML implementation' "$sync"
rm -r src/components/PreviewProbe
cmp original "$components/qmldir"
mv src/components/Badge/Badge.h Badge.hidden
expect_error 'check native component registrations' "$sync"
mv Badge.hidden src/components/Badge/Badge.h
cmp original "$components/qmldir"
cat > tst_probe.qml <<'QML'
import QtQuick
import QtTest
import MD3E.Components as M
TestCase {
    name: "PreviewSync"
    M.Badge { id: probe }
    function test_value() { verify(probe.implicitWidth > 0); }
}
QML
qmltestrunner -import "$qml" -input tst_probe.qml
sed 's/M.Badge/M.TabButton/' tst_probe.qml > tst_private.qml
expect_error 'TabButton is not a type' qmltestrunner -import "$qml" -input tst_private.qml
cat > tools/gallery/Main.qml <<'QML'
import QtQuick
ProbePage {
    Component.onCompleted: {
        console.log("preview=" + value);
        Qt.callLater(Qt.quit);
    }
}
QML
cat > tools/gallery/ProbePage.qml <<'QML'
import QtQuick
import MD3E.Components as M
Item {
    M.Badge { id: probe }
    readonly property int value: probe.implicitWidth > 0 ? ProbeTokens.offset + 42 : 0
}
QML
printf 'pragma Singleton\nimport QtQuick\nQtObject { readonly property int offset: 1 }\n' > tools/gallery/ProbeTokens.qml
launch 43
# Same file size, possibly the same filesystem timestamp.
sed -i 's/offset + 42/offset + 84/' tools/gallery/ProbePage.qml
launch 85
rm tools/gallery/ProbePage.qml tools/gallery/ProbeTokens.qml
expect_error 'ProbePage is not a type' timeout 10 tools/run-gallery-preview.sh
[[ ! -e $qml/QtMD3E/Gallery/ProbePage.qml && ! -e $qml/QtMD3E/Gallery/ProbeTokens.qml ]]
printf 'import QtQuick\nItem { Component.onCompleted: { console.log("preview=removed"); Qt.callLater(Qt.quit); } }\n' > tools/gallery/Main.qml
launch removed
runtime_files > after
cmp before after
cmp original "$components/qmldir"
[[ -z $(find "$qml/MD3E" -name '*.qml' -print -quit) ]]

mv gallery-preview/modules.list modules.saved
expect_error "missing $work/gallery-preview/modules.list" "$sync"
printf 'MD3E/Components\ninvalid\n' > gallery-preview/modules.list
expect_error 'invalid module in' "$sync"
for required in MD3E/Components MD3E/Color MD3E/Theme MD3E/Icons; do
    grep -Fxv "$required" modules.saved > gallery-preview/modules.list
    expect_error "missing $required in" "$sync"
    cmp original "$components/qmldir"
done
mv modules.saved gallery-preview/modules.list
cmp original "$components/qmldir"

mv src/components src/hidden
expect_error 'missing directory:' timeout 5 tools/run-gallery-preview.sh
mv src/hidden src/components
mv tools/gallery/Main.qml tools/gallery/Main.hidden
expect_error 'missing Gallery entry:' "$sync"
mv tools/gallery/Main.hidden tools/gallery/Main.qml
mv gallery-preview/modules/MD3E/Components gallery-preview/modules/MD3E/hidden
expect_error 'modules/MD3E/Components/qmldir' "$sync"
mv gallery-preview/modules/MD3E/hidden gallery-preview/modules/MD3E/Components
theme_info=gallery-preview/modules/MD3E/Theme/md3e_theme.qmltypes
mv "$theme_info" Theme.hidden
expect_error 'missing typeinfo in' "$sync"
mv Theme.hidden "$theme_info"
cmp original "$components/qmldir"
mv gallery-preview/modules/MD3E/Theme gallery-preview/modules/MD3E/hidden
expect_error 'modules/MD3E/Theme/qmldir' "$sync"
cmp original "$components/qmldir"
