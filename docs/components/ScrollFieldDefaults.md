# ScrollFieldDefaults 滚轮默认值

[ScrollField](ScrollField.md) · [ScrollFieldColors](ScrollFieldColors.md) · [截图](../screenshots/ScrollField/Default.png)

`ScrollFieldDefaults` 是单例，提供 `scrollFieldHeight: 120`、`shape: 16`、`colors(overrides)` 和 `Item` Component。`Item` 接收 `index`、`selected`、`enabled`，默认按最少两位本地化数字显示并在选中与未选中排版之间做快速空间过渡。

![ScrollField 默认项](../screenshots/ScrollField/Default.png)

自定义 `field` 时应保留这三个上下文属性和可访问描述；不要依赖内部 Loader 的 parent 层级。
