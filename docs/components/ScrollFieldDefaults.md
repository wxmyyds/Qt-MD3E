# ScrollFieldDefaults 滚轮默认值

[ScrollField](ScrollField.md) · [ScrollFieldColors](ScrollFieldColors.md) · [截图](../screenshots/ScrollField/Default.png)

`ScrollFieldDefaults` 是单例，提供 `scrollFieldHeight: 120`、`shape: 16`和 `colors(overrides)`。默认数字项 `ScrollFieldItem` 接收 `index`、`selected`、`enabled`，默认按最少两位本地化数字显示并在选中与未选中排版之间做快速空间过渡。

![ScrollField 默认项](../screenshots/ScrollField/Default.png)

自定义 `field` 时，根项应提供可写的 `index` 和 `selected` 属性，继承父项的 `enabled` 状态。请保留可访问描述，不要依赖内部父项层级。
