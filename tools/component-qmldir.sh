#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
root=$(cd "$(dirname "$0")/.." && pwd)
source_dir="$root/src/components"

fail() {
    printf 'MD3E.Components: %s\n' "$*" >&2
    exit 1
}

[[ $# == 1 && -f $1 ]] || fail "expected a generated qmldir file: $*"
[[ -d $source_dir ]] || fail "missing directory: $source_dir"
manifest=$1
[[ -z $(find "$source_dir" -name '*.qml' -print -quit) ]] || fail 'unexpected QML implementation in src/components'
grep -Fxq 'module MD3E.Components' "$manifest" || fail "wrong module: $manifest"
if grep -Eq '\.qml$' "$manifest"; then fail "unexpected QML entry: $manifest"; fi
info=$(awk '$1 == "typeinfo" {print $2}' "$manifest")
[[ -n $info && -f $(dirname "$manifest")/$info ]] || fail "missing typeinfo: $manifest"

# A header may export multiple types. Private helpers must not appear in exports.
expected=$(awk '
    /^class [A-Za-z_][A-Za-z_0-9]* (final )?:/ {name=$2}
    /^[[:space:]]*QML_ELEMENT[[:space:]]*$/ {print name}
' "$source_dir"/*/*.h | sort)
actual=$(sed -n 's/.*"MD3E\.Components\/\([[:alnum:]_]*\) 1\.0".*/\1/p' "$(dirname "$manifest")/$info" | sort)
[[ -n $expected && -n $actual ]] || fail 'empty native registration list'
[[ -z $(uniq -d <<< "$expected") ]] || fail 'duplicate component name'
diff -u --label 'QML_ELEMENT declarations' --label "$info" <(printf '%s\n' "$expected") <(printf '%s\n' "$actual") \
    || fail 'check native component registrations and rebuild MD3E.Components'
