#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
repo=$(cd "$(dirname "$0")/../.." && pwd)
bundle="$repo/gallery-preview"

fail() {
    printf 'Gallery preview: %s\n' "$*" >&2
    exit 1
}

[[ -d $bundle/modules ]] || fail "missing $bundle/modules; extract the latest Gallery Preview artifact into gallery-preview/"
stage=$(mktemp -d "$bundle/.qml.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
cp -a "$bundle/modules/." "$stage/"

for module in MD3E/Color MD3E/Theme MD3E/Icons MD3E/Components QtMD3E/Gallery; do
    [[ -f $stage/$module/qmldir ]] || fail "missing $bundle/modules/$module/qmldir"
done

for manifest in "$stage"/*/*/qmldir; do
    dir=${manifest%/*}
    module=${dir#"$stage/"}
    grep -Fxq "module ${module//\//.}" "$manifest" || fail "invalid $bundle/modules/$module/qmldir"
    sed -i '/^prefer /d' "$manifest"
    if [[ $module == MD3E/Components ]]; then
        sed -i '/\.qml$/d' "$manifest"
        "$repo/tools/component-qmldir.sh" >> "$manifest"
    fi
    if [[ $module == QtMD3E/Gallery ]]; then
        source_dir="$repo/tools/gallery"
    else
        name=${module##*/}
        source_dir="$repo/src/${name,,}"
    fi
    while read -r line; do
        file=${line##* }
        case "$line" in
            'optional plugin '*|'plugin '*)
                [[ -f $dir/lib$file.so ]] || fail "missing $bundle/modules/$module/lib$file.so" ;;
            *' '*.qml)
                [[ -f $source_dir/$file ]] || fail "missing QML source: $source_dir/$file"
                if [[ $module == MD3E/Components ]]; then
                    subdir="$dir/${file%/*}"
                    mkdir -p "$subdir"
                    printf 'import MD3E.Components auto\n' > "$subdir/qmldir"
                fi
                ln -sr "$source_dir/$file" "$dir/$file" ;;
        esac
    done < "$manifest"
done

[[ -f $stage/QtMD3E/Gallery/Main.qml ]] || fail "missing Gallery entry: QtMD3E/Gallery/Main.qml"

if [[ -e $bundle/qml ]]; then
    previous=$(mktemp -d "$bundle/.previous.XXXXXXXX")
    mv -T "$bundle/qml" "$previous"
    if ! mv -T "$stage" "$bundle/qml"; then
        mv -T "$previous" "$bundle/qml"
        fail "cannot publish $bundle/qml"
    fi
    rm -rf -- "$previous"
else
    mv -T "$stage" "$bundle/qml"
fi
