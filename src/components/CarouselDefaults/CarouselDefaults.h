#pragma once

#include "../Style/Defaults.h"

namespace md3e {

class CarouselDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal minSmallItemSize READ minSmallItemSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal maxSmallItemSize READ maxSmallItemSize NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal itemSpacing READ itemSpacing NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap contentPadding READ contentPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QString singleAdvanceFlingBehavior READ singleAdvanceFlingBehavior NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QString multiBrowseFlingBehavior READ multiBrowseFlingBehavior NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QString noSnapFlingBehavior READ noSnapFlingBehavior NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static CarouselDefaults *instance()
    {
        static CarouselDefaults defaults;
        return &defaults;
    }
    qreal minSmallItemSize() const { return Appearance::token("carousel.minimumSmallWidth").toReal(); }
    qreal maxSmallItemSize() const { return Appearance::token("carousel.maximumSmallWidth").toReal(); }
    qreal itemSpacing() const { return Appearance::token("carousel.spacing").toReal(); }
    QVariantMap contentPadding() const { return QVariantMap{{QStringLiteral("start"), 0}, {QStringLiteral("top"), 0}, {QStringLiteral("end"), 0}, {QStringLiteral("bottom"), 0}}; }
    QString singleAdvanceFlingBehavior() const { return QStringLiteral("singleAdvance"); }
    QString multiBrowseFlingBehavior() const { return QStringLiteral("multiBrowse"); }
    QString noSnapFlingBehavior() const { return QStringLiteral("noSnap"); }
};

} // namespace md3e
