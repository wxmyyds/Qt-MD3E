#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
shopt -s nullglob
repo=$(cd "$(dirname "$0")/../.." && pwd)
bundle="$repo/gallery-preview"
modules="$bundle/modules"
if [[ $# == 2 ]]; then
    bundle=$1
    modules=$2
elif [[ $# != 0 ]]; then
    printf 'Usage: %s [preview-dir native-module-dir]\n' "$0" >&2
    exit 1
fi

fail() {
    printf 'Gallery preview: %s\n' "$*" >&2
    exit 1
}

[[ -d $modules ]] || fail "missing native modules: $modules"
mkdir -p "$bundle"
stage=$(mktemp -d "$bundle/.qml.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT

# Only native registrations belong to the runtime. Never copy a QML entry or
# resource redirect from the build that produced the executable.
for module in MD3E/Color MD3E/Theme MD3E/Icons MD3E/Animation MD3E/Components QtMD3E/Gallery; do
    dir="$stage/$module"
    mkdir -p "$dir"
    manifest="$dir/qmldir"
    case $module in
        MD3E/Color|MD3E/Theme|MD3E/Components)
            native="$modules/$module"
            [[ -f $native/qmldir ]] || fail "missing $native/qmldir"
            grep -Fxq "module ${module//\//.}" "$native/qmldir" || fail "invalid $native/qmldir"
            sed '/^prefer /d; /\.qml$/d' "$native/qmldir" > "$manifest"
            plugin=$(awk '$1 == "plugin" || ($1 == "optional" && $2 == "plugin") {print $NF}' "$manifest")
            [[ -n $plugin && -f $native/lib$plugin.so ]] || fail "missing plugin in $native"
            cp "$native/lib$plugin.so" "$native/"*.qmltypes "$dir/"
            ;;
        *) printf 'module %s\n' "${module//\//.}" > "$manifest" ;;
    esac
    if [[ $module == MD3E/Components ]]; then
        "$repo/tools/component-qmldir.sh" --stage "$dir" >> "$manifest"
        continue
    fi
    if [[ $module == QtMD3E/Gallery ]]; then
        source_dir="$repo/tools/gallery"
    else
        name=${module##*/}
        source_dir="$repo/src/${name,,}"
    fi
    [[ -d $source_dir ]] || fail "missing source directory: $source_dir"
    for file in "$source_dir"/*.qml; do
        filename=${file##*/}
        type=${filename%.qml}
        [[ -f $file && $type =~ ^[A-Z][A-Za-z0-9_]*$ ]] || fail "invalid QML source: $file"
        prefix=
        if grep -Eq '^[[:space:]]*pragma[[:space:]]+Singleton([[:space:];]|$)' "$file"; then
            prefix='singleton '
        fi
        printf '%s%s 1.0 %s\n' "$prefix" "$type" "$filename" >> "$manifest"
        ln -sr "$file" "$dir/$filename"
    done
done

[[ -f $stage/QtMD3E/Gallery/Main.qml ]] || fail "missing Gallery entry: $repo/tools/gallery/Main.qml"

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
