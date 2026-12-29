import QtQuick

TitleAppBar {
    property real collapsedHeight: _spec.smallHeight
    property rect contentPadding: TopAppBarDefaults.contentPadding
    _padding: contentPadding
    expandedHeight: subtitle ? _spec.largeWithSubtitleHeight : _spec.largeHeight
    _minimumHeight: collapsedHeight
    _titleLineHeight: _spec.largeTitleLineHeight
    _subtitleLineHeight: _spec.largeSubtitleLineHeight
    _titleStyle: _spec.largeTitle
    _subtitleStyle: _spec.largeSubtitle
    _titleBottom: _spec.largeTitleBottom
}
