# Qt-MD3E

Modular Material Design 3 Expressive Component Library for Qt.

Qt-MD3E provides MD3E design tokens (shape, motion, typography), an M3
semantic colour-role system, an optional native Material Color Utilities (MCU)
engine, and Qt Quick components built on top of them. Modules are split so that
optional parts (MCU, Animation, Icons, Components, Gallery) can be enabled or
disabled independently at CMake configure time.

## Modules

| CMake target | QML module | Role |
| --- | --- | --- |
| `md3e_color` | `MD3E.Color` | Semantic colour roles, colour engine interface, default (Clavis) palette |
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
| `MD3E_BUILD_GALLERY` | `ON` | Build the local `Qt-MD3E-Gallery` preview tool |

When `MD3E_WITH_MCU=OFF` the asynchronous engine is not compiled and the theme
uses the built-in static palette; the rest of the library is unchanged.

## Gallery

`Qt-MD3E-Gallery` is a local development aid living in `src/gallery/` (ignored
by git; see `.gitignore`). It links the real modules, shows components in the
centre, lists categories on the left, offers property and state controls on the
right, and supports Light/Dark plus seed-colour changes.

```bash
./build/bin/Qt-MD3E-Gallery
```

## Tools

`tools/generate_palette.py` regenerates `src/color/ColorPalette.{h,cpp}` from
the Clavis default palette JSON in `tests/data/`.

## Licensing

Qt-MD3E is licensed under GPL-3.0-or-later (see `LICENSE`). Third-party
notices are kept in `licenses/`; the bundled material-color-utilities and
Google Sans Flex font keep their own licenses in their respective directories.
