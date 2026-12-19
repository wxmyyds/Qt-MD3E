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

"$sync"
cp "$components/qmldir" original
expect_error "Missing Gallery QML in" env MD3E_QML_DIR="$work/missing" timeout 5 gallery-preview/bin/Qt-MD3E-Gallery
[[ -L $qml/QtMD3E/Gallery/Main.qml && -L $qml/MD3E/Theme/Appearance.qml ]]
[[ -z $(find "$qml" -xtype l -print -quit) ]]
if grep -r '^prefer ' "$qml" --include=qmldir; then exit 1; fi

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
mkdir src/components/OtherProbe
printf 'import QtQuick\nItem {}\n' > src/components/OtherProbe/OtherProbe.qml
cp src/components/PreviewProbe/ProbeDetail.qml src/components/OtherProbe/
expect_error 'duplicate type ProbeDetail' "$sync"
rm -r src/components/OtherProbe
rm src/components/PreviewProbe/PreviewProbe.qml
expect_error 'missing entry:' "$sync"
cmp with-probe "$components/qmldir"
rm -r src/components/PreviewProbe
"$sync"
cmp original "$components/qmldir"
[[ ! -e $components/PreviewProbe.qml && ! -e $components/ProbeDetail.qml ]]
expect_error 'PreviewProbe is not a type' qmltestrunner -import "$qml" -input tst_probe.qml

mv src/components src/hidden
expect_error 'missing directory:' timeout 5 tools/run-gallery-preview.sh
mv src/hidden src/components
mv tools/gallery/Main.qml tools/gallery/Main.hidden
expect_error 'missing QML source:' "$sync"
mv tools/gallery/Main.hidden tools/gallery/Main.qml
manifest=gallery-preview/modules/QtMD3E/Gallery/qmldir
sed -i.bak '/ Main[.]qml$/d' "$manifest"
expect_error 'missing Gallery entry:' "$sync"
[[ -L $qml/QtMD3E/Gallery/Main.qml ]]
mv "$manifest.bak" "$manifest"
mv gallery-preview/modules/MD3E/Components gallery-preview/modules/MD3E/hidden
expect_error 'modules/MD3E/Components/qmldir' "$sync"
cmp original "$components/qmldir"
