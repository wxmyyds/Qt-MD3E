# Qt-MD3E 架构

[返回首页](../README.md) · [组件总览](components.md) · [Gallery 预览](gallery.md)

## 组件登记与磁盘预览

组件库使用 C++17 和 Qt Quick 实现。正式库与 Gallery 使用同一套原生类型；QML 只用于应用侧调用、示例和测试。

- 视觉组件使用 `QQuickItem`、`QQuickPaintedItem` 和 Qt 场景图，状态与样式使用 `QObject`。应用可直接在 C++ 中构造原生对象。QML 调用通过 `QML_ELEMENT` 使用同一个类；创建调用方提供的 `QQmlComponent` 插槽、执行 JavaScript 回调需要对应的引擎。
- [StateLayer](components/StateLayer.md) 由宿主提供状态和尺寸。GUI 线程计算互斥状态、目标颜色与透明度；内部填充项首次动效时创建动画，场景图同步时才生成所需纹理，淡出结束释放节点。圆角使用设备像素比对应的抗锯齿图像，直角只需单色像素。只有形状、尺寸、颜色或设备像素比变化才需要更新填充，透明度由场景图合成。

### 正式组件库

- [组件清单](../src/components/CMakeLists.txt) 在 `component_native` 中列出源文件。公开组件和变体以唯一的顶层类型名注册，如 `SliderTrack`、`TabRowPrimaryIndicator`；单例同时声明 `QML_SINGLETON`。共享基类和布局、绘制辅助类不提供可创建的 QML 入口。
- [组件清单检查脚本](../tools/component-qmldir.sh) 对照源码中的 `QML_ELEMENT` 声明与 `qmldir` 指向的 `.qmltypes` 导出，并拒绝组件 QML 实现文件。
- `Appearance` 提供按需读取的令牌分组。各 `Defaults` 工厂每次创建独立的样式实例；未覆盖的字段跟随主题，显式写入只覆盖对应字段。持有 QML 工厂返回值的组件保留对象引用，不改变其父对象。

### Gallery 运行时

1. [启动器](../tools/run-gallery-preview.sh) 选择解压包或本地构建的原生运行环境。两种入口共用[同步脚本](../tools/gallery/sync-preview-qml.sh)。
2. 脚本按构建时生成的 `modules.list` 复制 Color、Theme、Icons、Components 和已构建的 Animation 插件及类型信息，去掉 `prefer` 重定向，核对组件导出。只有 `tools/gallery/` 下的页面从工作区发现。
3. 脚本在预览目录内生成临时导入树，用相对符号链接指向源码。校验成功后替换 `qml/`，不向正式库的安装目录写入文件。同步失败时停止启动并报告路径，不使用旧页面。
4. [原生入口](../tools/gallery/main.cpp) 从 `MD3E_QML_DIR` 加载 `QtMD3E.Gallery.Main`。启动器为本次运行关闭 QML 磁盘缓存，避免快速同尺寸编辑后命中旧内容。

Gallery 不作为库依赖，不参与安装导出。预览运行环境包含启动程序、原生模块的运行库、插件、模块元数据和许可证。修改 Gallery 页面后重启即可，修改原生类型后需要重新构建对应模块或更新预览包。

## 依赖方向

```text
MD3E.Components → MD3E.Color、MD3E.Theme、MD3E.Icons
MD3E.Animation  → MD3E.Theme
MD3E.Theme      → MD3E.Color、[可选 md3e_mcu]
md3e_mcu        → MD3E.Color、cirrus_mcu
MD3E.Icons 和 MD3E.Color 不依赖其他 MD3E 模块
```

- `MD3E.Color` 提供 46 个语义颜色角色、`ColorEngine` C++ 抽象接口与 `ColorUtils` 颜色计算工具。它不依赖
  MCU 或任何其他 MD3E 模块。
- `MD3E.Theme` 负责主题状态（`themeMode`、`themeScheme`、`seedColor`、`colorSpec`、
  `contrastLevel`）、角色覆盖与静态/动态配色调度。新主题默认请求 spec 2025；MCU 下默认 tonal-spot 动态调色板
  使用 2025，其他不支持该规范的方案采用有效规范 2021。静态配色使用内置默认调色板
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
  组件使用的动效令牌仍由 `MD3E.Theme` 提供。
- `MD3E.Icons` 为可选模块（可独立构建），但 `MD3E.Components` 依赖它（`Button`
  使用 `MaterialSymbol` 渲染图标）；启用 Components 时要求启用 Icons。
- `MD3E.Components` 依赖 Color、Theme、Icons，按模块整体启用。组件目录用于区分公开入口和内部实现。
  Gallery 与[文档截图场景](components.md#截图生成与核对)直接使用这些入口，均不是库的运行时依赖。

## 主题配置和设计令牌

- QML 的 `Theme` 对应 C++ 的 `md3e::ThemeController::instance()`。单例构造完成后初始化底色，
  生成和校验成功后先提交底色、配置与引擎连接，再同步发出通知。通知回调中再次调用配置 setter 时，
  按请求顺序校验和排队，等当前批次通知完成后逐个发布，在最外层调用返回前完成；
  引擎生成期间不允许递归生成。未知模式、非有限对比度等无效输入保留原状态并报告错误。
- `Theme.colorSpec` 是请求值；`Theme.effectiveColorSpec` 是上次提交的调色板使用的规范。默认请求规范为 2025；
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
- `Fonts.ui` 默认继承应用字体，不注册或替换正文字体，`Fonts.mono` 默认为 Qt 解析的系统等宽字体。
  两者均可赋值，15 个 `Typography` 样式跟随前者，`Fonts.numeric` 跟随后者。
  排版样式分别提供 `family`、`pixelSize`、`lineHeight`、`weight` 和 `letterSpacing`；固定行高配合 `Text.FixedHeight` 使用。
  QML 中将 `Fonts.ui` 或 `Fonts.mono` 赋为 `undefined` 可恢复默认跟随；赋一个具体族名则为显式选择。
  文本插槽按字段应用排版令牌，保留可识别的显式字号、字重和字体族。若 `Text` 在初始化时把同值赋值与未设置合并，Qt 公共接口无法区分两者；要固定应用字体族，可显式设置 `Fonts.ui`。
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

[构建选项](../README.md#模块与选项) 控制正式库的模块级裁剪，不支持逐个启用组件。至少保留 Color 或 Icons 之一。关闭 Color 时不能启用 Theme、MCU 或依赖它们的模块。

## 安装与验证

- `cmake/Install.cmake` 从已启用的 Qt 目标读取 QML 输出路径和插件名。共享库安装到
  标准库目录；插件、`qmldir` 和类型信息按 URI 安装到 `MD3E_QML_INSTALL_DIR`。
- `find_package(Qt-MD3E CONFIG REQUIRED)` 导出 `Qt-MD3E::` 目标和 `MD3E_QML_IMPORT_PATH`。
  启用 MCU 时安装其 Apache-2.0 许可和静态链接依赖。
- `COMPONENTS` 与 `OPTIONAL_COMPONENTS` 按导出目标检查模块，名称区分大小写：Color、Theme、Animation、Icons、Components、MCU。
- Linux CI 测试 MCU 开关、关闭 Animation、仅 Theme 与 Color、仅 Color 与 MCU、仅 Color、仅 Icons 七种配置。
  每组先运行对应模块的测试，再移动安装目录和原构建目录，用 `tests/consumer/` 独立配置、
  链接并运行 C++ 示例，使用单独的 `qmltestrunner` 进程从安装目录重新执行 QML 测试。
