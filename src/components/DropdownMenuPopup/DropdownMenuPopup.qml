import QtQuick

MenuPopupBase {
    property DropdownMenuPopupPositionProvider popupPositionProvider: MenuDefaults.rememberDropdownMenuPopupPositionProvider(MenuAnchorPosition.Below)
    _provider: popupPositionProvider
}
