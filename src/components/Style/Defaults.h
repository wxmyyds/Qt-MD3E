#pragma once

#include "StyleValues.h"
#include <QRectF>
#include <QSizeF>

namespace md3e::style {

class Defaults : public QObject {
    Q_OBJECT
    QML_ANONYMOUS

  public:
    explicit Defaults(QObject *parent = nullptr) : QObject(parent)
    {
        connect(Appearance::instance(), &Appearance::tokensChanged, this, &Defaults::tokensChanged);
    }

  signals:
    void tokensChanged();

  protected:
    static QVariantMap sizeTokens(const char *path, const QString &key)
    {
        return Appearance::token(path).toMap().value(key).toMap();
    }
    static QVariantMap padding(qreal start, qreal top, qreal end, qreal bottom)
    {
        return {{QStringLiteral("start"), start}, {QStringLiteral("top"), top},
                {QStringLiteral("end"), end}, {QStringLiteral("bottom"), bottom}};
    }
    static QVariantMap stroke(qreal width, const QColor &color)
    {
        return {{QStringLiteral("width"), width}, {QStringLiteral("color"), color}};
    }
};

} // namespace md3e::style
