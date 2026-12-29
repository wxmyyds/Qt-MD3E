import QtQuick
import MD3E.Color
import MD3E.Theme

SearchOverlay {
    property real shape: SearchBarDefaults.inputFieldShape
    property real dropdownShape: Appearance.search.resultsRadius
    property real dropdownGapSize: Appearance.search.resultsGap
    property color dropdownScrimColor: ColorScheme.applyAlpha(Appearance.search.scrimColor, Appearance.search.scrimOpacity)
    _full: false
    _connected: false
    _shape: shape
    _dropdownShape: dropdownShape
    _gap: dropdownGapSize
    _maxRatio: Appearance.search.withGapMaxResultsRatio
    _scrim: dropdownScrimColor
}
