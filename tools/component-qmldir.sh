#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
shopt -s nullglob
root=$(cd "$(dirname "$0")/.." && pwd)
source_dir="$root/src/components"

fail() {
    printf 'MD3E.Components: %s\n' "$*" >&2
    exit 1
}

[[ -d $source_dir ]] || fail "missing directory: $source_dir"
declare -A names=()
entries=()
stage=
if [[ $# == 2 && $1 == --stage ]]; then
    stage=$2
    [[ -d $stage ]] || fail "missing staging directory: $stage"
    shift 2
fi
for file in "$source_dir"/*/*.qml; do
    relative=${file#"$source_dir/"}
    component=${relative%%/*}
    name=${relative##*/}
    name=${name%.qml}
    [[ -f $file ]] || fail "missing file: $file"
    [[ $component =~ ^[A-Z][A-Za-z0-9_]*$ && $name =~ ^[A-Z][A-Za-z0-9_]*$ ]] || fail "invalid type name: $relative"
    [[ -f $source_dir/$component/$component.qml ]] || fail "missing entry: $source_dir/$component/$component.qml"
    [[ ! ${names[$name]+found} ]] || fail "duplicate type $name: ${names[$name]} and $relative"
    names[$name]=$relative
    if [[ -n $stage ]]; then
        ln -sr "$file" "$stage/$name.qml"
    fi
    if [[ $component == "$name" ]]; then
        prefix=
        if grep -q '^pragma Singleton$' "$file"; then prefix='singleton '; fi
        entries+=("$prefix$name 1.0 $name.qml")
    else
        entries+=("internal $name $name.qml")
    fi
done
((${#entries[@]})) || fail "no components found under $source_dir"

if (( $# == 0 )); then
    printf '%s\n' "${entries[@]}"
else
    [[ $# == 1 && -f $1 ]] || fail "expected a generated qmldir file: $*"
    grep -E '\.qml$' "$1" | sort | diff -u --label "$1" --label "$source_dir" - \
        <(printf '%s\n' "${entries[@]}" | sort) || fail 'check QML_FILES in src/components/CMakeLists.txt'
fi
