#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
work=$(mktemp -d "$root/gallery-preview/sync test.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
cd "$work"
cp -a "$root/src" "$root/tools" .
mkdir gallery-preview
cp -a "$root/gallery-preview/"{bin,lib,modules} gallery-preview/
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
    find gallery-preview/{bin,lib,modules} -type f -print0 | sort -z | xargs -0 sha256sum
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
[[ -L $qml/QtMD3E/Gallery/Main.qml && -L $qml/MD3E/Theme/Appearance.qml ]]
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

mkdir src/components/PreviewProbe
printf 'import QtQuick\nItem { property int value: detail.value; ProbeDetail { id: detail } }\n' > src/components/PreviewProbe/PreviewProbe.qml
printf 'import QtQuick\nItem { readonly property int value: 42 }\n' > src/components/PreviewProbe/ProbeDetail.qml
printf 'import QtQuick\nimport QtTest\nimport MD3E.Components\nTestCase { name: "PreviewSync"; PreviewProbe { id: probe } function test_value() { compare(probe.value, 42); } }\n' > tst_probe.qml
expect_error QML_FILES tools/component-qmldir.sh original
"$sync"
grep -Fxq 'internal ProbeDetail ProbeDetail.qml' "$components/qmldir"
qmltestrunner -import "$qml" -input tst_probe.qml
sed 's/PreviewProbe/ProbeDetail/' tst_probe.qml > tst_private.qml
expect_error 'ProbeDetail is not a type' qmltestrunner -import "$qml" -input tst_private.qml
cp "$components/qmldir" with-probe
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
import MD3E.Theme
import MD3E.Components
Item {
    PreviewProbe { id: probe }
    readonly property int value: probe.value + ProbeTokens.offset
}
QML
printf 'pragma Singleton\nimport QtQuick\nQtObject { readonly property int offset: 1 }\n' > src/theme/ProbeTokens.qml
launch 43
# Same file size, possibly the same filesystem timestamp.
sed -i 's/value: 42/value: 84/' src/components/PreviewProbe/ProbeDetail.qml
launch 85
mkdir src/components/OtherProbe
printf 'import QtQuick\nItem {}\n' > src/components/OtherProbe/OtherProbe.qml
cp src/components/PreviewProbe/ProbeDetail.qml src/components/OtherProbe/
expect_error 'duplicate type ProbeDetail' "$sync"
rm -r src/components/OtherProbe
rm src/components/PreviewProbe/PreviewProbe.qml
expect_error 'missing entry:' "$sync"
cmp with-probe "$components/qmldir"
rm -r src/components/PreviewProbe
expect_error 'PreviewProbe is not a type' timeout 10 tools/run-gallery-preview.sh
rm tools/gallery/ProbePage.qml src/theme/ProbeTokens.qml
expect_error 'ProbePage is not a type' timeout 10 tools/run-gallery-preview.sh
[[ ! -e $qml/QtMD3E/Gallery/ProbePage.qml && ! -e $qml/MD3E/Theme/ProbeTokens.qml ]]
printf 'import QtQuick\nItem { Component.onCompleted: { console.log("preview=removed"); Qt.callLater(Qt.quit); } }\n' > tools/gallery/Main.qml
launch removed
# Existing bundles may contain a compiled Badge. It must not outlive the source.
mv src/components/Badge Badge
printf 'import QtQuick\nimport MD3E.Components\nItem { Badge {} }\n' > tools/gallery/Main.qml
expect_error 'Badge is not a type' timeout 10 tools/run-gallery-preview.sh
mv Badge src/components/Badge
"$sync"
runtime_files > after
cmp before after
cmp original "$components/qmldir"
[[ ! -e $components/PreviewProbe.qml && ! -e $components/ProbeDetail.qml ]]
expect_error 'PreviewProbe is not a type' qmltestrunner -import "$qml" -input tst_probe.qml

mv src/components src/hidden
expect_error 'missing directory:' timeout 5 tools/run-gallery-preview.sh
mv src/hidden src/components
mv tools/gallery/Main.qml tools/gallery/Main.hidden
expect_error 'missing Gallery entry:' "$sync"
mv tools/gallery/Main.hidden tools/gallery/Main.qml
mv gallery-preview/modules/MD3E/Components gallery-preview/modules/MD3E/hidden
expect_error 'modules/MD3E/Components/qmldir' "$sync"
mv gallery-preview/modules/MD3E/hidden gallery-preview/modules/MD3E/Components
mv gallery-preview/modules/MD3E/Theme gallery-preview/modules/MD3E/hidden
expect_error 'modules/MD3E/Theme/qmldir' "$sync"
cmp original "$components/qmldir"
