# Qt-MD3E

Qt-MD3E 是基于 Qt 6.8+ 和 C++17 的原生 Qt Quick Material Design 3 Expressive 组件库。它提供语义颜色、主题、排版、动效、图标和 Qt Quick 组件，可按模块裁剪。

[组件总览](docs/components.md) · [Gallery 预览](docs/gallery.md) · [架构与主题](docs/ARCHITECTURE.md) · [协作规则](AGENTS.md)

## 预览组件

无需构建即可在[组件总览](docs/components.md)查看各变体的浅色、深色对照图。要交互体验组件，请运行 Gallery。

**已准备好预览包时，新增、修改或删除 Gallery 示例 QML 后只需退出并重新运行：**

```bash
./tools/run-gallery-preview.sh
```

启动器只从当前工作区读取 Gallery 页面；组件和主题由原生插件提供，修改库后需重新构建或更新预览包。首次准备、从源码构建、添加示例和故障排查见 [Gallery 预览](docs/gallery.md)。Gallery 不属于正式库，也不是应用运行时依赖。

## 在应用中使用

将安装好的 QML 模块加入导入路径后，可以通过模块别名避免与 Qt Quick Controls 的同名类型冲突：

```qml
import QtQuick
import QtQuick.Controls
import MD3E.Components as M
import MD3E.Theme

ApplicationWindow {
    width: 400
    height: 240
    visible: true
    color: Theme.colors.surface

    M.Button {
        anchors.centerIn: parent
        onClick: () => Theme.setDark(!Theme.dark)
        Text { text: "切换主题" }
    }
}
```

正文默认继承应用字体族，库不内置、注册或替换正文字体。应用可显式设置 `Fonts.ui`，字体匹配和回退由 Qt 与平台处理。图标使用 `Material Symbols Rounded`，需由运行环境提供。

组件默认读取 `Theme.colors`。用 `Theme.setSeedColor()` 设置种子色，用 `Theme.setRoles({primary: "#6750a4", onPrimary: "#ffffff"})` 批量覆盖颜色。生成失败时保留上一次成功的主题，错误见 `Theme.errorString`。详见 [颜色角色](docs/ARCHITECTURE.md#颜色角色)。

## 构建与测试

本地开发需要 CMake 3.21+、C++17 编译器和 Qt 6.8+（Core、Gui、Qml）。启用 Icons（含构建 Components 时）还需要 Qt Quick 开发包。测试另需 Qt Test，运行 QML 测试需要 `qmltestrunner` 和 Qt Quick、QtTest 等 QML 模块。以下示例使用 Ninja，在仓库根目录执行：

```bash
cmake -S . -B build -G Ninja
cmake --build build
ctest --test-dir build --output-on-failure
```

### 模块与选项

| CMake 选项 | 默认值 | 构建目标 | 用途与依赖 |
| --- | --- | --- | --- |
| `MD3E_BUILD_COLOR` | `ON` | `md3e_color` | `MD3E.Color`：语义颜色、引擎接口、默认调色板 |
| `MD3E_BUILD_THEME` | 跟随 Color | `md3e_theme` | `MD3E.Theme`：明暗主题、种子色、调色板和设计令牌；依赖 Color |
| `MD3E_WITH_MCU` | 跟随 Color | `md3e_mcu` | 可选的 Material Color Utilities 原生引擎；依赖 Color |
| `MD3E_BUILD_ANIMATION` | 跟随 Theme | `md3e_animation` | `MD3E.Animation`：动效曲线与时长；依赖 Theme |
| `MD3E_BUILD_ICONS` | `ON` | `md3e_icons` | `MD3E.Icons`：Material Symbols 渲染器，可独立使用 |
| `MD3E_BUILD_COMPONENTS` | 跟随 Theme | `md3e_components` | `MD3E.Components`：公开组件；依赖 Color、Theme 和 Icons |
| `MD3E_BUILD_GALLERY` | `OFF` | `Qt-MD3E-Gallery` | Linux 本地预览工具；需要 Components 及其依赖，QML 从源码加载 |
| `BUILD_TESTING` | `ON` | — | 构建并注册已启用模块的测试 |

“跟随”指首次配置时的默认值。切换已有构建目录的配置时请检查 CMake 缓存。至少保留 Color、Icons 之一。关闭 MCU 后仍可使用静态配色、手动覆盖和自定义引擎。关闭 Animation 不会关闭组件动效。

## 安装与接入

本地可用 `cmake --install build --prefix "$PWD/build/prefix"` 安装到独立目录。在使用方的 `CMAKE_PREFIX_PATH` 中加入该目录，然后链接所需目标：

```cmake
find_package(Qt-MD3E CONFIG REQUIRED COMPONENTS Components)
target_link_libraries(my_app PRIVATE Qt-MD3E::md3e_components)
```

- 只导出已启用的模块。`COMPONENTS` 和 `OPTIONAL_COMPONENTS` 使用区分大小写的 `Color`、`Theme`、`Animation`、`Icons`、`Components`、`MCU`；省略时加载已安装目标。
- C++ 头文件使用 `md3e/` 前缀，例如 `#include <md3e/ThemeController.h>`。
- 包配置提供 `MD3E_QML_IMPORT_PATH`。在加载 QML 前将它加入引擎导入路径，或为应用设置 `QML_IMPORT_PATH`。安装路径默认是前缀下的 `<CMAKE_INSTALL_LIBDIR>/qt6/qml`；自定义 `MD3E_QML_INSTALL_DIR` 时使用相对路径以支持迁移。
- [独立使用方测试](tests/consumer/) 验证迁移后的安装包。正式 CI、打包和发布通过 GitHub Actions 执行。当前验证平台为 Linux，Windows 和 macOS 尚未验证。

## 许可与归属

项目采用 [MIT 许可](LICENSE)。[Material Color Utilities](third-party/material-color-utilities/README.md) 和 [第三方许可文件](licenses/) 分别遵循其原有许可。
