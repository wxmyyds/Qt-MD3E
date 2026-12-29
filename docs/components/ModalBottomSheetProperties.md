# ModalBottomSheetProperties

[ModalBottomSheet](ModalBottomSheet.md) · [ModalBottomSheetDefaults](ModalBottomSheetDefaults.md) · [截图](../screenshots/BottomSheet/Modal.png)

![模态底部面板](../screenshots/BottomSheet/Modal.png)

`ModalBottomSheetProperties` 是可传给 `ModalBottomSheet.properties` 的 Qt 值对象，公开 `shouldDismissOnBackPress` 和 `shouldDismissOnClickOutside` 两个 bool，默认均为 true。

```qml
import QtQuick
import MD3E.Components as M

M.ModalBottomSheetProperties {
    shouldDismissOnClickOutside: false
}
```

它只描述关闭策略，不改变面板状态、遮罩颜色或输入阻拦。
