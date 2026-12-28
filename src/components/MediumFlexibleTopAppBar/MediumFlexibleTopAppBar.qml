import QtQuick

TitleAppBar {
    property real collapsedHeight: _spec.smallHeight
    property rect contentPadding: TopAppBarDefaults.contentPadding
    _padding: contentPadding
    expandedHeight: subtitle ? _spec.mediumWithSubtitleHeight : _spec.mediumHeight
    _minimumHeight: collapsedHeight
    _titleLineHeight: _spec.mediumTitleLineHeight
    _subtitleLineHeight: _spec.mediumSubtitleLineHeight
    _titleStyle: _spec.mediumTitle
    _subtitleStyle: _spec.mediumSubtitle
    _titleBottom: _spec.mediumTitleBottom
}
