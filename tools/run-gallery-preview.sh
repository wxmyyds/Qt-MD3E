#!/bin/sh
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
bundle="$root/gallery-preview"
app="$bundle/bin/Qt-MD3E-Gallery"
if [ ! -x "$app" ] || [ ! -d "$bundle/lib" ]; then
    printf 'Gallery preview: extract the Gallery Preview artifact into %s (expected bin/Qt-MD3E-Gallery and lib/)\n' "$bundle" >&2
    exit 1
fi
"$root/tools/gallery/sync-preview-qml.sh"
export LD_LIBRARY_PATH="$bundle/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export MD3E_QML_DIR="$bundle/qml"
export QT_FORCE_STDERR_LOGGING=1
exec "$app" "$@"
