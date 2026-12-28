import QtQuick

CardBase {
    id: card
    property var border: CardDefaults.outlinedCardBorder(enabled)
    _border: border
    shape: CardDefaults.outlinedShape
    colors: CardDefaults.outlinedCardColors()
    elevation: CardDefaults.outlinedCardElevation()
}
