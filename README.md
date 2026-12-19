# Qt-MD3E

Modular Material Design 3 Expressive Component Library for Qt. Requires Qt 6.8 or newer.

Component design and behavior follow the [official Material Design 3 components](https://m3.material.io/components). See the [component index](docs/components.md) for implementation status and documented differences.

Qt-MD3E provides MD3E design tokens (shape, motion, typography), an M3
semantic colour-role system, an optional native Material Color Utilities (MCU)
engine, and Qt Quick components built on top of them. Modules are split so that
optional parts can be selected at CMake configure time. Theme and MCU require
Color, Animation requires Theme, and Components requires Theme and Icons.
Icons can also be built on its own.

## Modules

| CMake target | QML module | Role |
| --- | --- | --- |
| `md3e_color` | `MD3E.Color` | Semantic colour roles, colour engine interface, default palette |
| `md3e_theme` | `MD3E.Theme` | Light/Dark mode, seed colour, scheme, role overrides, static/dynamic palettes |
| `md3e_animation` | `MD3E.Animation` | MD3E expressive motion curves and durations |
| `md3e_icons` | `MD3E.Icons` | Material Symbols renderer |
| `md3e_components` | `MD3E.Components` | MD3E component library |

`MD3E.Color` never depends on MCU. MCU is an optional concrete
`md3e::ColorEngine` that `MD3E.Theme` uses when it is available; applications
can plug in their own engine through the same interface.

## Build

```bash
cmake -S . -B build -G Ninja
cmake --build build
```

CMake options:

| Option | Default | Meaning |
| --- | --- | --- |
| `MD3E_WITH_MCU` | `ON` | Build the bundled native MCU engine (requires a C++ compiler; no third-party dependencies beside Qt) |
| `MD3E_BUILD_COLOR` | `ON` | Build `MD3E.Color` (required by Theme/Components) |
| `MD3E_BUILD_THEME` | `ON` | Build `MD3E.Theme` |
| `MD3E_BUILD_ANIMATION` | `ON` | Build `MD3E.Animation` |
| `MD3E_BUILD_ICONS` | `ON` | Build `MD3E.Icons` |
| `MD3E_BUILD_COMPONENTS` | `ON` | Build `MD3E.Components` |
| `MD3E_BUILD_GALLERY` | `OFF` | Optionally build the `Qt-MD3E-Gallery` preview tool in `tools/gallery/` |

Theme generates palettes synchronously. With `MD3E_WITH_MCU=OFF` the default
engine is static. Failed generation leaves the current theme unchanged and
reports an error through `Theme.errorString`. The QML singleton `Theme` is backed
directly by `md3e::ThemeController::instance()`. Configure it with setters such
as `Theme.setDark(false)`. The read-only `Theme.effectiveColorSpec` describes
the published palette, not necessarily the requested `Theme.colorSpec`.

## Installed package

Install with `cmake --install build --prefix /path/to/prefix`. Pass that prefix
in the consuming project's `CMAKE_PREFIX_PATH`:

```cmake
find_package(Qt-MD3E CONFIG REQUIRED COMPONENTS Components)
target_link_libraries(my_app PRIVATE Qt-MD3E::md3e_components)
```

Only enabled targets are exported. Component names are case-sensitive:
`Color`, `Theme`, `Animation`, `Icons`, `Components` and `MCU`. Omit `COMPONENTS` to
load the installed targets without requiring a particular module. Use
`OPTIONAL_COMPONENTS` for optional targets. CI verifies Linux builds and
relocatable packages; Windows and macOS are not validated.

C++ headers use the `md3e/` prefix, e.g.
`#include <md3e/ThemeController.h>`. The package sets `MD3E_QML_IMPORT_PATH`
to the installed QML root. Add it to the engine's import paths before loading
QML or set `QML_IMPORT_PATH` for the application. The default install location
is `<CMAKE_INSTALL_LIBDIR>/qt6/qml` under the prefix. Set
`MD3E_QML_INSTALL_DIR` to another **relative** path to keep it relocatable.
See `tests/consumer/` for the standalone package check.

## Gallery

`Qt-MD3E-Gallery` is a local preview tool living in `tools/gallery/`. It is
opt-in (never built by default), links the real MD3E modules, shows components in
the centre, lists categories on the left, offers collapsible property and state
controls on the right, and supports Light/Dark plus seed-colour changes. The
library never depends on it.

Build and run it explicitly from source:

```bash
cmake -S . -B build -G Ninja -DMD3E_BUILD_GALLERY=ON
cmake --build build
./build/bin/Qt-MD3E-Gallery
```

A prebuilt bundle that loads its QML from disk at runtime is produced only by
manually triggering the `Gallery Preview` workflow in GitHub Actions. Extract
the Linux archive into a clean `gallery-preview/` directory inside this
checkout. It should contain `bin/`, `lib/`, `modules/` and `licenses/`. Use the repository
launcher (Bash and GNU coreutils are required):

```bash
./tools/run-gallery-preview.sh
```

Restart the launcher after QML edits. It rebuilds the disk import tree in
`gallery-preview/qml/` from Qt's module metadata and source links. It discovers
`src/components/<Name>/<Name>.qml` and internal QML helpers in the same folder
without recompiling. This registers types, not Gallery pages: add examples and
controls explicitly. Keep the library's `src/components/CMakeLists.txt` list
in sync before submitting. Changes to C++ or other module registrations need
a matching new artifact. Older bundles without `modules/` must be replaced.

The extracted bundle is git-ignored and isolated inside the repository: the
launcher sets `LD_LIBRARY_PATH`, `MD3E_QML_DIR` and `QT_FORCE_STDERR_LOGGING`
only for its child process. It installs nothing into the system or the home
directory. The library’s own build, install and tests do not include the Gallery.

## Colour roles

Use `Theme.colors.primary`, `Theme.colors.onSurfaceVariant`, or any of the
[46 semantic roles](docs/ARCHITECTURE.md#颜色角色). The standalone Color module
exposes the same palette as `ColorScheme`. Pass lowerCamelCase names to
`Theme.setRoles({primary: "#6750a4", onPrimary: "#ffffff"})`. Set the seed
separately with `Theme.setSeedColor()`. Only engine results use snake_case
keys and include the additional `source_color` metadata. The built-in engines
preserve seed alpha; MCU generates roles from RGB. Dynamic QML bindings can
use `Theme.colors[name]`, `Theme.color(name)` or `ColorScheme.color(name)`.

## Tools

`tools/generate_palette.py` generates `src/color/ColorPalette.h` and the private
`src/color/ColorRoles_p.h` table from the bundled palettes in `src/color/data/`.

## Licensing

Qt-MD3E is licensed under the MIT License (see `LICENSE`). Third-party notices
are kept in `licenses/` and next to the bundled material-color-utilities code
and the Google Sans Flex font, each under its own license.
