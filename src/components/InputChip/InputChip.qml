import QtQuick

SelectableChipBase {
    property Component avatar: null
    _avatar: avatar
    horizontalArrangement: InputChipDefaults.horizontalArrangement(_hasAvatar, leadingIcon !== null, _hasTrailing)
    contentPadding: InputChipDefaults.contentPadding(_hasAvatar, leadingIcon !== null, _hasTrailing)
    shapes: InputChipDefaults.shapes()
    colors: InputChipDefaults.tonalInputChipColors()
    elevation: InputChipDefaults.inputChipElevation()
    border: InputChipDefaults.inputChipBorder(enabled, selected)
}
