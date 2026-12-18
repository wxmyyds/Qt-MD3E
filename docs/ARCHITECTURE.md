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
MD3E.Color ──┬─> MD3E.Theme ──> [MCU 可选实现 md3e::McuColorEngine]
             ├─> MD3E.Animation
             ├─> MD3E.Icons ──> MD3E.Components
             └─> MD3E.Components ──> MD3E.Theme
MD3E.Components 必选依赖：MD3E.Color、MD3E.Theme、MD3E.Icons
```

- `MD3E.Color` 是纯基座：提供 49 个 M3 语义角色、按状态层模型派生的 `col*`
  颜色角色、`ColorEngine` C++ 抽象接口与 `ColorUtils` 颜色计算工具。它不依赖
  MCU 或任何其他 MD3E 模块。
- `MD3E.Theme` 负责主题状态（`themeMode`、`themeScheme`、`seedColor`、`colorSpec`、
  `contrastLevel`）、角色覆盖与静态/动态配色调度。静态配色使用内置默认调色板
  （spec 2021，种子 `#669cb1`，Light/Dark 两套），数据位于
  `src/color/data/default-palette-{dark,light}.json`，由 `tools/generate_palette.py`
  生成 `ColorPalette.{h,cpp}`；动态配色在启用 MCU 时同步生成，或通过
  `setColorEngine()` 接入自定义引擎。
- `MD3E.WithMcu`（编译期宏 `MD3E_HAS_MCU`）由 `md3e_mcu` 目标导出：启用时
  `Theme` 自动加载 `McuColorEngine` 作为默认引擎；关闭时 `Theme` 的静态配色、
  手动角色覆盖和主题切换全部保持可用。
- `MD3E.Animation` 为可选模块，不参与 `MD3E.Components` 的依赖；关闭 Animation 时，
  组件使用的动效 token 仍由 `MD3E.Theme` 提供。
- `MD3E.Icons` 为可选模块（可独立构建），但 `MD3E.Components` 依赖它（`Button`
  使用 `MaterialSymbol` 渲染图标）；启用 Components 时要求启用 Icons。
- `MD3E.Components` 依赖 Color、Theme、Icons；组件目录 `src/components/<Component>/`
  预留组件级裁剪。

## 颜色角色

所有组件颜色经由语义角色访问（`Theme.colors.colPrimary`、`ColorScheme.colOnSurface`、
`Theme.m3colors.m3surface` 等）。每个角色都允许在任意层级手动指定：

1. `Theme.colors` 上的属性赋值（单次覆盖）；
2. `Theme.setRole("primary", "#ff0000")` / `Theme.setRoles({...})`（覆盖状态，
   `clearRoleOverrides()` 恢复）；
3. 组件构造参数 / `roleOverrides` 属性。

显式指定的角色始终优先于引擎输出；未指定时使用引擎或默认调色板的值。

## 构建裁剪

顶层 CMake 选项：`MD3E_BUILD_COLOR`、`MD3E_BUILD_THEME`、
`MD3E_BUILD_ANIMATION`、`MD3E_BUILD_ICONS`、`MD3E_BUILD_COMPONENTS`、
`MD3E_WITH_MCU`、`MD3E_BUILD_GALLERY`。当前裁剪粒度是模块级；组件级裁剪
留待阶段三，通过 `src/components/<Component>/` 独立构建单元预留。
