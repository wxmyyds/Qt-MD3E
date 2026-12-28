import QtQuick

CardBase {
    id: card
    property var border: null
    _border: border
    shape: CardDefaults.shape
    colors: CardDefaults.cardColors()
    elevation: CardDefaults.cardElevation()
}
