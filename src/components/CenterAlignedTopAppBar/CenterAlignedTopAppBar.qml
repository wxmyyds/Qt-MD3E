import QtQuick

TitleAppBar {
    property rect contentPadding: TopAppBarDefaults.contentPadding
    _padding: contentPadding
    titleHorizontalAlignment: Qt.AlignHCenter
    colors: TopAppBarDefaults.centerAlignedTopAppBarColors()
}
