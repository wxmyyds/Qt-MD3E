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
- 从 Actions 下载的解压产物放在本地 `gallery-preview/`（已加入 `.gitignore`）；
  启动脚本 `tools/run-gallery-preview.sh` 仅在子进程内设置 `LD_LIBRARY_PATH`
  与 `MD3E_QML_DIR`，不修改系统 Qt、用户目录或其它项目。

## 依赖方向

```
MD3E.Components → MD3E.Color、MD3E.Theme、MD3E.Icons
MD3E.Animation  → MD3E.Theme
MD3E.Theme      → MD3E.Color、[可选 md3e_mcu]
md3e_mcu        → MD3E.Color、cirrus_mcu
MD3E.Icons 和 MD3E.Color 不依赖其他 MD3E 模块
```

- `MD3E.Color` 是纯基座：提供 49 个 M3 语义角色、按状态层模型派生的 `col*`
  颜色角色、`ColorEngine` C++ 抽象接口与 `ColorUtils` 颜色计算工具。它不依赖
  MCU 或任何其他 MD3E 模块。
- `MD3E.Theme` 负责主题状态（`themeMode`、`themeScheme`、`seedColor`、`colorSpec`、
  `contrastLevel`）、角色覆盖与静态/动态配色调度。静态配色使用内置默认调色板
  （spec 2021，种子 `#669cb1`，Light/Dark 两套），数据位于
  `src/color/data/default-palette-{dark,light}.json`，由 `tools/generate_palette.py`
  生成 `ColorPalette.{h,cpp}`；动态配色在启用 MCU 时同步生成，或通过
  `setColorEngine()` 接入自定义引擎。自定义引擎由调用方持有，销毁后
  `engineReady` 变为 `false`，需显式选择引擎或重置主题。
- 静态引擎不支持开启动态配色，修改种子只更新 `source_color`，不重新生成静态色。
  引擎须返回 49 个有效原始角色和 `source_color`。引擎报错或结果缺失、无效时，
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

所有组件颜色经由语义角色访问（`Theme.colors.colPrimary`、`ColorScheme.colOnSurface`、
`Theme.m3colors.m3surface` 等）。每个角色都允许在任意层级手动指定：

- `Theme.colors` 属性赋值、`ColorScheme.setRole()` 和 `Theme.setRole()` 共用
  `ColorPalette` 中的一份覆盖表。切换主题和刷新引擎只更新底色，不重放覆盖值。
- `primary` 与 `m3primary` 表示同一原始角色；`colPrimary` 是独立的派生角色。
  `sourceColor` 与 `source_color` 也共享覆盖项，覆盖它不会改变引擎的种子参数。
- `Theme.setRoles({...})` 先校验整批输入，未知角色、无效颜色或同一角色的冲突值
  均返回 `false`，且不修改任何覆盖。导出时原始角色使用下划线名称，半透明色保留
  `#AARRGGBB`。使用 `Theme.clearRole(name)` 或 `Theme.clearRoleOverrides()` 恢复底色。
- Hover / Active 派生色使用内容色向容器色叠加 8% / 10%。透明度由 `ColorScheme`
  提供，`Appearance.interaction` 读取相同数值。组件实例的显式颜色设置优先。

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
- CI 测试 MCU 开关、关闭 Animation、仅 Theme 与 Color、仅 Color、仅 Icons 六种配置。
  每组先运行对应模块的测试，再移动安装目录和原构建目录，用 `tests/consumer/` 独立配置、
  链接并运行 C++ 示例，使用单独的 `qmltestrunner` 进程从安装目录重新执行 QML 测试。
