#!/bin/sh
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
if [ "${1:-}" = --build-tree ]; then
    bundle="$2/gallery-preview"
    app="$2/libexec/Qt-MD3E-Gallery"
    modules=$3
    shift 3
else
    bundle="$root/gallery-preview"
    app="$bundle/bin/Qt-MD3E-Gallery"
    modules="$bundle/modules"
    if [ ! -x "$app" ] || [ ! -d "$bundle/lib" ]; then
        printf 'Gallery preview: extract the Gallery Preview artifact into %s (expected bin/Qt-MD3E-Gallery and lib/)\n' "$bundle" >&2
        exit 1
    fi
    export LD_LIBRARY_PATH="$bundle/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi
"$root/tools/gallery/sync-preview-qml.sh" "$bundle" "$modules"
export MD3E_QML_DIR="$bundle/qml"
export QT_FORCE_STDERR_LOGGING=1
export QML_DISABLE_DISK_CACHE=1
exec "$app" "$@"
