#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
if [[ $# -lt 1 || ! -d $1/MD3E/Components ]]; then
    echo "Usage: $0 <qml-import-dir> [Family[/Scene] ...]" >&2
    exit 1
fi
imports=$(cd "$1" && pwd)
shift
for filter in "$@"; do
    if [[ ! $filter =~ ^[A-Z][[:alnum:]]*(/[A-Z][[:alnum:]]*)?$ ]] ||
       [[ $filter != */* && ! -d $here/$filter ]] ||
       [[ $filter == */* && ! -f $here/$filter.qml ]]; then
        echo "Unknown screenshot family or scene: $filter" >&2
        exit 1
    fi
done
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
ln -s "$here" "$stage/scenes"
cp "$here/Capture.qml" "$stage/"
mkdir -p "$here/../../docs/screenshots"
cd "$here/../../docs/screenshots"
{
    printf 'import QtQuick\nCapture { scenes: [\n'
    for path in "$here"/*/*.qml; do
        name=${path#"$here"/}
        name=${name%.qml}
        [[ $name =~ ^[A-Z][[:alnum:]]*/[A-Z][[:alnum:]]*$ ]] || exit 1
        if (( $# )); then
            match=false
            for filter in "$@"; do
                if [[ $name == "$filter" || $name == "$filter/"* ]]; then match=true; fi
            done
            "$match" || continue
        fi
        mkdir -p "${name%/*}"
        printf '    "%s",\n' "$name"
    done
    printf '] }\n'
} > "$stage/tst_Capture.qml"
grep -q '    "' "$stage/tst_Capture.qml" || { echo 'No matching scenes' >&2; exit 1; }
QT_IM_MODULE=compose QT_IM_MODULES=compose \
    QT_SCALE_FACTOR=1 QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software \
    qmltestrunner -import "$imports" -input "$stage/tst_Capture.qml"
