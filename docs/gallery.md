# Gallery 预览

[返回首页](../README.md) · [组件总览](components.md) · [加载原理](ARCHITECTURE.md#组件登记与磁盘预览)

Gallery 直接运行仓库里的组件和示例。**准备一次原生运行环境，之后改 QML 只需重启。** 它不监视文件，也不会自动生成组件的导航、示例或属性面板。

## 日常使用

已有 `gallery-preview/` 时，在仓库根目录运行：

```bash
./tools/run-gallery-preview.sh
```

修改后关闭窗口，再运行同一条命令。不要直接运行解压目录中的二进制文件，不要手动编辑生成的 `gallery-preview/qml/`。从源码构建的用户使用下方的构建目录入口，刷新流程相同。

| 改动 | 需要做什么 |
| --- | --- |
| 修改 QML 组件、QML 内部类型、QML 令牌或 Gallery 页面 | 保存源码并重启 |
| 新增、重命名或删除 QML 类型 | 同步更新引用，再重启；无须更新预览包 |
| 修改组件、颜色或主题的 C++ 实现、原生交互令牌、插件接口、内嵌字体、启动程序，或更换不兼容的 Qt 运行环境 | 更新对应的原生运行环境 |
| 提交正式组件库 | 维护正式 CMake 清单及测试，由 CI 验证构建与安装；这一步不影响本地预览 |

## 壁纸默认取色

启用 MCU 的 Gallery 在启动时从桌面个性化配置的全局 `wallpaper.path` 读取本地图片，直接调用 MCU 提取种子色。仅在 Gallery 预览程序中访问，不改变库本身的桌面依赖；不读取 per-mode 或 per-monitor 选择，也不处理多屏。设置来源优先级为 `CLAVIS_PERSONALIZATION_CONFIG`、`CLAVIS_CONFIG_HOME/config.json`、`$XDG_CONFIG_HOME/clavis/config.json`（未设置 XDG 时为 `$HOME/.config/clavis/config.json`）。没有有效图片或未启用 MCU 时保留内置种子色 `#669cb1`。手动输入种子色可临时覆盖壁纸色；重置主题会重新应用 Gallery 提供的壁纸种子色。

侧栏和属性面板使用中文名称，页面标题同时标出英文名称。组件名与变体名按 Material 目录显示，示例用途不作为变体名。可在[组件总览](components.md)中按公开 QML 类型查阅用法，并对照浅色、深色截图。

Gallery 窗口使用 `surfaceContainer` 作为底色，左侧导航和中间页面透出同一背景。组件示例卡片使用 `surfaceBright`，标准菜单仍使用 `surfaceContainerLow`。动态主题默认请求规范 2025；静态引擎仍固定使用 2021。

## 首次准备

以下两种方式任选一种。Linux 启动器需要 Bash、GNU coreutils、grep、sed 和 awk。运行环境需要相匹配的 Qt Quick、Controls、Layouts 等 QML 模块。图标默认使用系统中的 `Material Symbols Rounded` 字体。

### 使用预览包

1. 从 GitHub Actions 的 **Gallery Preview** 成功运行中下载 `Qt-MD3E-Gallery-linux-x86_64`。预览包必须包含与源码匹配的原生组件和主题插件；缺少 `MD3E.Components` 原生插件的包不能运行 `StateLayer`。
2. 解开下载的 ZIP，将其中的 `Qt-MD3E-Gallery-linux-x86_64.tar.gz` 解压到当前仓库的空目录 `gallery-preview/`。检查该目录直接包含 `bin/`、`lib/`、`modules/` 和 `licenses/`，不要多套一层目录。
3. 运行 `./tools/run-gallery-preview.sh`。该目录已被 Git 忽略。运行库和 QML 导入路径只对本次启动生效，不用安装到系统或用户目录。

### 从源码构建一次

如需自行构建，准备 [构建环境](../README.md#构建与测试)。下面的配置构建 Gallery、Components 及其依赖，无需启用 Animation：

```bash
cmake -S . -B build-gallery -G Ninja \
    -DMD3E_BUILD_GALLERY=ON -DBUILD_TESTING=OFF \
    -DMD3E_BUILD_ANIMATION=OFF
cmake --build build-gallery --target Qt-MD3E-Gallery
```

此后只执行以下命令。它调用仓库启动器，在 `build-gallery/gallery-preview/qml/` 生成独立的导入目录，不覆盖正式库的构建输出。

```bash
./build-gallery/bin/Qt-MD3E-Gallery
```

页面设置保存在 `ComponentPage`。外部示例首次访问时同步加载。

- **预览区**：切页后，只有示例通过 `canRelease()` 确认无需保留本地编辑、选择、滚动位置或进行中的操作，才会在排队的布局结束后释放。快速切回会取消释放。Snackbar 离页时仍释放消息队列。
- **交互状态**：打开过的菜单和对话框保留实例，避免丢失选项、滚动位置或编辑结果。调整过的滑块和滚动后的应用栏也保留当前值和位置。
- **按钮示例**：按钮和图标按钮页首次访问后保留实例。本地反复切页测试中，保留这两页比反复重建时的内存波动更小。
- **属性区**：只创建当前页的操作项，切页时销毁上一组控件，切回时从设置恢复。主题控制区不随页面切换销毁。

## 增删组件与示例

1. 原生组件在 `src/components/<Name>/` 定义 C++ 类型并通过 `QML_ELEMENT` 登记。QML 组件在 `src/components/<Name>/<Name>.qml` 定义公开类型。同目录中的其他 QML 文件为内部类型。名称以大写字母开头，在模块内唯一。当前只扫描这一层，不收集嵌套目录、脚本或其他资源。
2. 在 [Gallery.qml](../tools/gallery/Gallery.qml) 维护导航，在 [ComponentPage.qml](../tools/gallery/ComponentPage.qml) 接入示例并传入 `settings`，在 [PropertyPanel.qml](../tools/gallery/PropertyPanel.qml) 配置交互选项。示例直接使用库组件。可以在 `tools/gallery/` 直接添加独立的 QML 页面类型，无须把它编入程序。
3. 删除组件时同时删除失效的示例、属性绑定和其他调用。重启后检查浅色与深色主题、输入状态、窄窗口和从右向左布局（RTL）。
4. 在 [tools/screenshots/](../tools/screenshots/) 维护对应场景，按[截图生成说明](components.md#截图生成与核对)更新浅深色对照图。
5. 提交前更新 [正式组件清单](../src/components/CMakeLists.txt)、[组件总览](components.md)、独立文档和对应测试。正式库与预览共用同一份组件源码。

## 验证与排错

- **类型不可用**：检查终端中最早的 QML 报错、路径、文件名大小写和导入。删除后仍有引用会明确报错，不会加载旧包中的同名实现。
- **组件没有显示在侧栏**：类型注册不等于页面注册，检查导航和示例是否已接入。
- **缺少原生模块**：检查 `modules/MD3E/Color`、`modules/MD3E/Theme`、`modules/MD3E/Components` 和 `lib/`，确认解压完整且 Qt 版本匹配。纯 QML 模块不需要预编译插件。
- **离屏输入隔离**：仅设 `QT_QPA_PLATFORM=offscreen` 仍可能连接桌面输入法，导致其他应用丢失输入焦点。CTest 的 QML 测试和预览同步脚本会为测试进程指定 Qt 本地 Compose 插件。Linux 下手动运行 `qmltestrunner` 时请使用下面的独立 D-Bus 会话（从仓库根目录运行，替换最后的路径可测单个文件）。不要把这些变量写入桌面或 Shell 的全局配置，正常交互预览沿用系统输入法。

  ```bash
  QT_QPA_PLATFORM=offscreen QT_IM_MODULE=compose QT_IM_MODULES=compose \
    LD_LIBRARY_PATH="$PWD/gallery-preview/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
    dbus-run-session -- qmltestrunner -import "$PWD/gallery-preview/qml" -input tests/gallery
  ```

- **回归测试**：使用解压包并将相应 Qt 的 `qmltestrunner` 加入 `PATH` 后，运行 `tests/gallery/check-preview-sync.sh`。测试在仓库内的临时副本中启动同一程序，验证新增、修改、删除、错误提示和运行文件校验值，结束后清理副本。
