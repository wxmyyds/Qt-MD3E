# Qt-MD3E 架构

```
src/
  color/       MD3E.Color       语义颜色角色、ColorEngine 接口、内置默认调色板
  theme/       MD3E.Theme       Light/Dark、种子色、方案、角色覆盖、动态配色调度
  animation/   MD3E.Animation   MD3E 表达性动效 token
  icons/       MD3E.Icons       Material Symbols 渲染器
  components/  MD3E.Components  MD3E 组件（阶段二逐个实现）
tools/
  gallery/     Qt-MD3E-Gallery  本地预览工具（默认不构建，不参与库安装）
```

- `tools/gallery/` 是独立于库的预览工具：仅当显式设置 `-DMD3E_BUILD_GALLERY=ON`
  时才加入构建，链接真实的 MD3E 模块，库模块不依赖它，也不被安装规则导出。
- Gallery 归档复用安装树中的库、插件和许可证（MIT、Google Sans Flex OFL、MCU Apache-2.0），
  解包后核对许可证并通过仓库启动器验证实际产物。预览页面和控件仍从磁盘加载。
- 从 Actions 下载的解压产物放在本地 `gallery-preview/`（已加入 `.gitignore`）；
  启动脚本 `tools/run-gallery-preview.sh` 仅在子进程内设置 `LD_LIBRARY_PATH`、`MD3E_QML_DIR` 和
  `QT_FORCE_STDERR_LOGGING`，让 Qt 诊断信息输出到终端，不修改系统 Qt、用户目录或其它项目。

## 组件登记与磁盘预览

- 正式库只构建 `src/components/CMakeLists.txt` 的 `component_files` 显式清单。每个公开入口采用 `<Name>/<Name>.qml`，
  同目录其他 QML 文件也要列入清单，作为 `QT_QML_INTERNAL_TYPE` 登记。类型名以大写字母开头，在模块内唯一。
  不再导出早期占位类型 `MD3E.Components.README`。
- CI 用 `tools/component-qmldir.sh` 对照源码和 Qt 生成的 `qmldir`，检查遗漏、多余条目、重复类型和公开范围。
  预览也使用这份发现规则，允许开发阶段先在本地增删组件，再登记正式清单。
- Linux 预览包仅含 `bin/`、`lib/` 和 `modules/`（Qt 生成的模块元数据和插件）。首次使用新格式时需重新下载并解压到空目录。
  Actions 与本地启动共用仓库中的 `tools/gallery/sync-preview-qml.sh`。脚本从元数据移除资源重定向，保留插件、依赖和单例声明，
  在 `gallery-preview/` 内创建临时导入树，链接源码。源码仍按组件分目录；正式构建通过 `QT_RESOURCE_ALIAS`、
  磁盘预览通过同名链接把组件入口和内部文件放在同一模块根目录，满足 Qt 6.8 内部类型的可见性要求。
  校验成功后替换生成的 `qml/`；不要在其中手工编辑文件。
- 修改 QML 或增删组件后，退出并重新运行 `./tools/run-gallery-preview.sh`。不会监视文件或自动生成示例页面。
  删除组件时应同步清理调用它的页面。Gallery 导航、示例和属性面板由开发者显式维护。当前只发现一级组件目录下的 QML，
  不自动收集嵌套目录、脚本或资源。修改 C++、插件或其它模块的登记信息后需从 Actions 获取匹配的新包。
- 缺少必要目录、源码、插件或组件入口时，启动脚本报告路径并退出，不继续启动旧预览。应用显式指定 `MD3E_QML_DIR` 时只使用该目录作为 Gallery 入口；
  普通构建未指定时使用可执行文件旁的 `../qml`。

## 依赖方向

```
MD3E.Components → MD3E.Color、MD3E.Theme、MD3E.Icons
MD3E.Animation  → MD3E.Theme
MD3E.Theme      → MD3E.Color、[可选 md3e_mcu]
md3e_mcu        → MD3E.Color、cirrus_mcu
MD3E.Icons 和 MD3E.Color 不依赖其他 MD3E 模块
```

- `MD3E.Color` 提供 46 个语义颜色角色、`ColorEngine` C++ 抽象接口与 `ColorUtils` 颜色计算工具。它不依赖
  MCU 或任何其他 MD3E 模块。
- `MD3E.Theme` 负责主题状态（`themeMode`、`themeScheme`、`seedColor`、`colorSpec`、
  `contrastLevel`）、角色覆盖与静态/动态配色调度。静态配色使用内置默认调色板
  （spec 2021，种子 `#669cb1`，Light/Dark 两套），数据位于
  `src/color/data/default-palette-{dark,light}.json`，由 `tools/generate_palette.py`
  生成 `ColorPalette.h` 和私有表 `ColorRoles_p.h`；动态配色在启用 MCU 时同步生成，或通过
  `setColorEngine()` 接入自定义引擎。自定义引擎由调用方持有，销毁后
  `engineReady` 变为 `false`，需显式选择引擎或重置主题。
- 静态引擎不支持开启动态配色，修改种子只更新 `source_color`，不重新生成静态色。
  引擎须恰好返回 46 个有效的下划线命名角色和 `source_color`。引擎报错或结果不符合契约时，
  保留上次成功的配置和调色板，设置 `Theme.errorString`，不切换引擎或填充缺失颜色。
- `MD3E_WITH_MCU` 控制 `md3e_mcu` 的构建。启用时，`md3e_theme` 私有链接该库并定义 `MD3E_HAS_MCU`，
  `Theme` 自动加载 `McuColorEngine` 作为默认引擎；关闭时 `Theme` 的静态配色、
  手动角色覆盖和主题切换全部保持可用。
- `MD3E.Animation` 为可选模块，不参与 `MD3E.Components` 的依赖；关闭 Animation 时，
  组件使用的动效 token 仍由 `MD3E.Theme` 提供。
- `MD3E.Icons` 为可选模块（可独立构建），但 `MD3E.Components` 依赖它（`Button`
  使用 `MaterialSymbol` 渲染图标）；启用 Components 时要求启用 Icons。
- `MD3E.Components` 依赖 Color、Theme、Icons；组件目录 `src/components/<Component>/`
  预留组件级裁剪。

## 主题配置和设计令牌

- QML 只注册 `Theme`，直接对应 C++ 的 `md3e::ThemeController::instance()`。单例构造完成后初始化底色，
  生成和校验成功后先提交底色、配置与引擎连接，再同步发出通知。通知回调中再次调用配置 setter 时，
  按请求顺序校验和排队，等当前批次通知完成后逐个发布，在最外层调用返回前完成；
  引擎生成期间不允许递归生成。未知模式、非有限对比度等无效输入保留原状态并报告错误。
- `Theme.colorSpec` 是请求值；`Theme.effectiveColorSpec` 是上次提交的调色板使用的规范。
  静态配色固定为 2021，动态配色仅 tonal-spot、neutral、vibrant、expressive 支持 2025。
  成功执行 `Theme.reset()` 后发出 `themeReset()`，供编辑界面丢弃未生效的输入。
- `Theme.themeMode`、`dark`、`themeScheme`、`seedColor`、`colorSpec`、`contrastLevel` 和
  `dynamicColor` 是只读视图。用对应的 `Theme.set*()` 写入，例如将 `Theme.dark = false`
  迁移为 `Theme.setDark(false)`。不要给这些属性直接赋值。
- `ColorScheme.dark` 只读。单独使用 Color 时，`ColorScheme.resetToDefaults(dark)`
  切换静态调色板并清除覆盖，成功返回 `true`。Theme 控制器接管底色后，此调用返回
  `false` 且不改动状态；使用 `Theme.reset()` 重置配色。角色覆盖仍可直接写入。
- `Appearance.spacing` 的 `xSmall/small/medium/large` 默认分别为 4/8/16/24，
  与 `Appearance.rounding` 的各项数值一样可全局改写。强调曲线 `curves.emphasized`
  使用两段三次贝塞尔曲线；`Motion` 直接引用同一组令牌。
- `Fonts.ui` 默认为内置 Google Sans Flex，`Fonts.mono` 默认为 Qt 解析的系统等宽字体。
  两者均可赋值，15 个 `Typography` 样式跟随前者，`Fonts.numeric` 跟随后者。
  可分别赋值为 `Fonts.defaultUi`、`Fonts.defaultMono` 恢复默认字体。
  `Theme.reset()` 不重置字体、圆角或间距。

## 颜色角色

组件统一通过 `Theme.colors` 读取颜色，例如 `Theme.colors.onPrimary`。仅使用 Color 时，
`ColorScheme` 提供同一调色板。`Theme.colors[name]`、`Theme.color(name)` 及 `ColorScheme.color(name)` 均可用于响应式绑定。属性、`roleNames`、`roles()`、按名称查询与覆盖均使用小驼峰。

本库依据 [MD3 颜色角色](https://m3.material.io/styles/color/roles) 选用以下 46 项，不将它们视为所有平台的固定数量：

| 分组 | 角色 |
| --- | --- |
| 强调色（24） | `primary`、`onPrimary`、`primaryContainer`、`onPrimaryContainer`、`primaryFixed`、`primaryFixedDim`、`onPrimaryFixed`、`onPrimaryFixedVariant`；`secondary` 和 `tertiary` 各有同样八项 |
| 错误（4） | `error`、`onError`、`errorContainer`、`onErrorContainer` |
| 表面（10） | `surface`、`onSurface`、`onSurfaceVariant`、`surfaceDim`、`surfaceBright`、`surfaceContainerLowest`、`surfaceContainerLow`、`surfaceContainer`、`surfaceContainerHigh`、`surfaceContainerHighest` |
| 轮廓（2） | `outline`、`outlineVariant` |
| 反色（3） | `inverseSurface`、`inverseOnSurface`、`inversePrimary` |
| 辅助（3） | `shadow`、`scrim`、`surfaceTint` |

- 迁移：背景、背景内容、旧变体表面分别使用 `surface`、`onSurface`、`surfaceContainerHighest`。
  保留 `onSurfaceVariant`。旧前缀和派生角色不是别名。不再通过 Appearance 或控制器的单独属性查颜色。
- 引擎和静态 JSON 的角色键使用下划线。C++ 的 `ColorEngine::roleNames()` 列出 46 个引擎键，
  `roleToProperty()` 和 `propertyToRole()` 负责名称转换。引擎另返回 `source_color`，
  可通过只读 `Theme.colors.sourceColor` 查看；它不是角色。使用 `Theme.setSeedColor()` 改变生成参数。
- 两种内置引擎以 `QColor` 返回 `source_color`，保留种子原有精度和 Alpha 元数据，MCU 按 RGB 生成角色；从图片提取种子时仅统计完全不透明的采样像素，
  无可用像素时返回无效颜色。
- `Theme.colors.primary = "#123456"`、`ColorScheme.setRole()` 和 `Theme.setRole()` 共用一份覆盖表。
  `Theme.setRoles({primary: "#80112233", onPrimary: "#ffffff"})` 原子更新，未知角色或无效颜色
  使整批返回 `false`，半透明色以 `#AARRGGBB` 导出。主题切换和刷新保留覆盖；使用
  `Theme.clearRole(name)` 或 `Theme.clearRoleOverrides()` 恢复底色。
- 不预计算交互色。`Appearance.interaction` 提供悬停 0.08、聚焦与按下 0.10、拖动 0.16 的默认透明度。
  `StateLayer` 同时只绘制一个状态；按钮按下时由 `RippleEffect` 单独反馈。选中配色由宿主负责。

## 构建裁剪

顶层 CMake 选项：`MD3E_BUILD_COLOR`、`MD3E_BUILD_THEME`、
`MD3E_BUILD_ANIMATION`、`MD3E_BUILD_ICONS`、`MD3E_BUILD_COMPONENTS`、
`MD3E_WITH_MCU`、`MD3E_BUILD_GALLERY`。当前裁剪粒度是模块级；组件级裁剪
留待阶段三，通过 `src/components/<Component>/` 独立构建单元预留。
至少启用 Color 或 Icons 之一。关闭 Color 时不能启用 Theme、MCU 或依赖它们的模块。

## 安装与验证

- `cmake/Install.cmake` 从已启用的 Qt 目标读取 QML 输出路径和插件名。共享库安装到
  标准库目录；插件、`qmldir`、类型信息及 QML 源文件按 URI 安装到 `MD3E_QML_INSTALL_DIR`。
- `find_package(Qt-MD3E CONFIG REQUIRED)` 导出 `Qt-MD3E::` 目标和 `MD3E_QML_IMPORT_PATH`。
  启用 Theme 时随包安装 Google Sans Flex 的 OFL；启用 MCU 时安装其 Apache-2.0 许可和静态链接依赖。
- `COMPONENTS` 与 `OPTIONAL_COMPONENTS` 按导出目标检查模块，名称区分大小写：Color、Theme、Animation、Icons、Components、MCU。
- Linux CI 测试 MCU 开关、关闭 Animation、仅 Theme 与 Color、仅 Color 与 MCU、仅 Color、仅 Icons 七种配置。
  每组先运行对应模块的测试，再移动安装目录和原构建目录，用 `tests/consumer/` 独立配置、
  链接并运行 C++ 示例，使用单独的 `qmltestrunner` 进程从安装目录重新执行 QML 测试。
