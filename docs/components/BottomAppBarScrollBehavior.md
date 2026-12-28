# BottomAppBarScrollBehavior 停靠栏滚动行为

[概览](https://m3.material.io/components/toolbars/overview) · [规格与令牌](https://m3.material.io/components/toolbars/specs) · [指南](https://m3.material.io/components/toolbars/guidelines) · [无障碍](https://m3.material.io/components/toolbars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/BottomAppBarScrollBehavior) · [源码](../../src/components/BottomAppBarScrollBehavior/BottomAppBarScrollBehavior.qml) · [组件总览](../components.md)

![宿主示例：停靠工具栏的两种排列](../screenshots/Toolbars/Docked.png)

以 BottomAppBarDefaults.ExitAlwaysScrollBehavior {} 使用，语义对应 Compose Material 3 1.5.0 的 exitAlwaysScrollBehavior 工厂。向后阅读时栏收起，反向立即恢复；scrollBehavior 为 null 时固定。栏本身也可拖动，方向跟随底边。

| 属性 | 默认值与说明 |
| --- | --- |
| state | 自动创建 [BottomAppBarState](BottomAppBarState.md)，可替换 |
| flickable | Flickable，null；支持原生 ListView / Flickable |
| canScroll | bool，true；对应 Compose canScroll 回调的绑定表达 |
| reverseLayout | bool，false；反向列表从底端计算位移 |
| snapAnimationSpec | QtObject，FastSpatial 350 ms；null 关闭半程吸附 |
| isPinned | 只读 false |

共享项目已有 AppBarScrollBehavior，排除边界回弹；内容惯性由原生 Flickable 处理，不二次启动 fling 或暴露无效 flingAnimationSpec。Qt 不提供 Compose nestedScrollConnection 事件消费链。拖动栏释放后只吸附，不给列表附加惯性。启用吸附时，不足行程 1% 的偏移在滚动结束时归零。关闭吸附时，操作行未被裁切仍可交互。

每个行为只绑定一个栏。修改安全区 / 栏高时保留收起比例；禁用滚动或移除行为时不修改业务层 contentY。辅助技术启用时宿主应使用 null，保留控件访问。组件不自动探测 Android 触摸探索，也未用真实读屏软件验证。

完整布局示例见 [BottomAppBarDefaults](BottomAppBarDefaults.md)。
