#!/bin/sh
set -e
here="${1:-$(dirname "$(readlink -f "$0")")}"
componentDir="$here/qml/MD3E/Components"
repo="$(cd "$here/.." && pwd)"
[ -d "$componentDir" ] || exit 0
[ -d "$repo/src/components" ] || exit 0
cd "$componentDir"
for file in *.qml; do
    [ -L "$file" ] && rm -f "$file"
done
entries=""
for dir in "$repo"/src/components/*/; do
    [ -d "$dir" ] || continue
    name=$(basename "$dir")
    if [ -f "$dir/$name.qml" ]; then
        ln -s "../../../../src/components/$name/$name.qml" "$name.qml"
        entries="${entries}${name} 1.0 ${name}.qml
"
    fi
done
if [ -f "$repo/src/components/README.qml" ]; then
    ln -s "../../../../src/components/README.qml" README.qml
    entries="${entries}README 1.0 README.qml
"
fi
cat > qmldir <<QMLEOF
module MD3E.Components
export 1.0
linktarget md3e_componentsplugin
optional plugin md3e_componentsplugin
classname MD3E_ComponentsPlugin
typeinfo md3e_components.qmltypes
depends MD3E.Color
depends MD3E.Theme
depends MD3E.Icons
${entries}depends QtQuick
QMLEOF
