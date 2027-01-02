#pragma once

#include "ColorPalette.h"

namespace md3e {

class ColorUtils : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QString name READ name CONSTANT FINAL)
    Q_PROPERTY(QString version READ version CONSTANT FINAL)

  public:
    QString name() const { return QStringLiteral("MD3E.Color"); }
    QString version() const { return QStringLiteral("0.1.0"); }
    Q_INVOKABLE QColor mix(const QColor &a, const QColor &b, qreal amount = 0.5) const
    {
        return ColorPalette::mix(a, b, amount);
    }
    Q_INVOKABLE QColor applyAlpha(const QColor &color, qreal alpha) const
    {
        return ColorPalette::applyAlpha(color, alpha);
    }
    Q_INVOKABLE QStringList roleNames() const { return ColorPalette::roleNamesList(); }
};

} // namespace md3e
