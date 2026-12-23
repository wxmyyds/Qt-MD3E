# SnackbarVisuals 消息描述

[组件总览](../components.md) · [概览](https://m3.material.io/components/snackbar/overview) · [指南](https://m3.material.io/components/snackbar/guidelines) · [规格](https://m3.material.io/components/snackbar/specs) · [无障碍](https://m3.material.io/components/snackbar/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/SnackbarVisuals) · [源码](../../src/components/SnackbarVisuals/SnackbarVisuals.qml)

作为 [showSnackbar](SnackbarHostState.md) 的单个参数，Qt 用可声明的对象表示 Compose 1.5.0 的同名接口。

```qml
import QtQuick
import MD3E.Components as M

M.SnackbarVisuals {
    message: "邮件已归档"
    actionLabel: "撤销"
    withDismissAction: true
    duration: M.SnackbarDuration.Indefinite
}
```

| 属性 | 类型与默认值 |
| --- | --- |
| `message` | 必填 string，简短纯文本 |
| `actionLabel` | string 或 null，默认 null 表示没有操作；提供操作时使用非空单行文字 |
| `withDismissAction` | bool，默认 false，独立控制关闭按钮 |
| `duration` | [SnackbarDuration](SnackbarDuration.md) 枚举，无操作默认 Short，有操作默认 Indefinite |
