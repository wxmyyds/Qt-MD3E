#include "StyleValues.h"

namespace md3e::style {

QColor tint(const QColor &surface, const QColor &overlay)
{
    const qreal a = overlay.alphaF();
    const qreal b = (1 - a) * surface.alphaF();
    if (a + b == 0)
        return Qt::transparent;
    return QColor::fromRgbF((a * overlay.redF() + b * surface.redF()) / (a + b),
                            (a * overlay.greenF() + b * surface.greenF()) / (a + b),
                            (a * overlay.blueF() + b * surface.blueF()) / (a + b), a + b);
}

void apply(QObject *object, const QVariantMap &values)
{
    for (auto it = values.cbegin(); it != values.cend(); ++it) {
        const auto key = it.key().toLatin1();
        const auto *meta = object->metaObject();
        const int index = meta->indexOfProperty(key.constData());
        if (index < 0 || !meta->property(index).write(object, it.value()))
            qWarning("%s: invalid property or value for %s", meta->className(), key.constData());
    }
}

void copyProperties(const QObject *from, QObject *to, const QVariantMap &overrides)
{
    const auto *meta = from->metaObject();
    for (int i = QObject::staticMetaObject.propertyCount(); i < meta->propertyCount(); ++i) {
        const auto property = meta->property(i);
        if (!property.isWritable())
            continue;
        const auto key = QString::fromLatin1(property.name());
        if (key.startsWith(QLatin1String("_follow")))
            continue;
        if (!overrides.contains(key))
            property.write(to, property.read(from));
    }
    apply(to, overrides);
}

} // namespace md3e::style
