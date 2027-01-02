#pragma once

#include "../Style/Defaults.h"

namespace md3e {

class BottomAppBarDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QColor containerColor READ containerColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal containerElevation READ containerElevation NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal flexibleBottomAppBarHeight READ flexibleBottomAppBarHeight NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap flexibleContentPadding READ flexibleContentPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariant flexibleHorizontalArrangement READ flexibleHorizontalArrangement NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QVariantMap flexibleFixedHorizontalArrangement READ flexibleFixedHorizontalArrangement NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QRectF windowInsets READ windowInsets NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QObject * snapAnimationSpec READ snapAnimationSpec NOTIFY tokensChanged FINAL)

  public:
    using style::Defaults::Defaults;
    static BottomAppBarDefaults *instance()
    {
        static BottomAppBarDefaults defaults;
        return &defaults;
    }
    QColor containerColor() const { return Appearance::token("toolbar.standardContainerColor").value<QColor>(); }
    qreal containerElevation() const { return 0; }
    qreal flexibleBottomAppBarHeight() const { return Appearance::token("toolbar.containerSize").toReal(); }
    QVariantMap flexibleContentPadding() const { return QVariantMap{{QStringLiteral("start"), Appearance::token("toolbar.dockedPadding").toReal()}, {QStringLiteral("top"), 0}, {QStringLiteral("end"), Appearance::token("toolbar.dockedPadding").toReal()}, {QStringLiteral("bottom"), 0}}; }
    QVariant flexibleHorizontalArrangement() const { return QStringLiteral("spaceBetween"); }
    QVariantMap flexibleFixedHorizontalArrangement() const { return QVariantMap{{QStringLiteral("spacing"), Appearance::token("toolbar.dockedSpacing").toReal()}, {QStringLiteral("alignment"), int(Qt::AlignHCenter)}}; }
    QRectF windowInsets() const { return QRectF(0, 0, 0, 0); }
    QObject * snapAnimationSpec() const { return Appearance::token("animation.expressiveFastSpatial").value<QObject *>(); }
};

} // namespace md3e
