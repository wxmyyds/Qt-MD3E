#pragma once

#include "../Style/Defaults.h"

namespace md3e {

class BottomSheetDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal hiddenShape READ hiddenShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal expandedShape READ expandedShape NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal elevation READ elevation NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor scrimColor READ scrimColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal sheetPeekHeight READ sheetPeekHeight NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal sheetMaxWidth READ sheetMaxWidth NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QRectF standardWindowInsets READ standardWindowInsets NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QRectF modalWindowInsets READ modalWindowInsets NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static BottomSheetDefaults *instance()
    {
        static BottomSheetDefaults defaults;
        return &defaults;
    }
    qreal hiddenShape() const { return 0; }
    qreal expandedShape() const { return Appearance::token("bottomSheet.corner").toReal(); }
    QColor containerColor() const { return Appearance::token("bottomSheet.containerColor").value<QColor>(); }
    qreal elevation() const { return Appearance::token("bottomSheet.tonalElevation").toReal(); }
    QColor scrimColor() const { return ColorPalette::applyAlpha(Appearance::token("bottomSheet.scrimColor").value<QColor>(), Appearance::token("bottomSheet.scrimOpacity").toReal()); }
    qreal sheetPeekHeight() const { return 56; }
    qreal sheetMaxWidth() const { return Appearance::token("bottomSheet.maxWidth").toReal(); }
    QRectF standardWindowInsets() const { return QRectF(0, 0, 0, 0); }
    QRectF modalWindowInsets() const { return QRectF(0, 0, 0, 0); }
};

} // namespace md3e
