import QtQuick

TitleAppBar {
    property real collapsedHeight: _spec.smallHeight
    expandedHeight: subtitle ? _spec.mediumWithSubtitleHeight : _spec.mediumHeight
    _minimumHeight: collapsedHeight
    _titleLineHeight: _spec.mediumTitleLineHeight
    _subtitleLineHeight: _spec.mediumSubtitleLineHeight
    _titleStyle: _spec.mediumTitle
    _subtitleStyle: _spec.mediumSubtitle
}
