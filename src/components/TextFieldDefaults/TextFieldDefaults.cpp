#include "TextFieldDefaults.h"

#include <QQmlEngine>
#include <QQmlProperty>

namespace md3e {

FieldDefaults::FieldDefaults(QObject *parent) : QObject(parent), m_spec(Appearance::instance()->textField())
{
    watch("minWidth", SIGNAL(minWidthChanged()));
    watch("minHeight", SIGNAL(minHeightChanged()));
    watch("radius", SIGNAL(roundedShapeChanged()));
}

void FieldDefaults::watch(const char *key, const char *signal)
{
    QQmlProperty(m_spec, QString::fromLatin1(key)).connectNotifySignal(this, signal);
}

QVariantMap FieldDefaults::padding(const char *vertical, const QVariant &start, const QVariant &top,
                                   const QVariant &end, const QVariant &bottom) const
{
    // Only omitted edges contribute dependencies. Reading the existing token
    // object's wrapper lets the caller's QML binding observe those properties.
    const auto read = [this](const char *key) {
        if (auto *engine = qmlEngine(this))
            return engine->newQObject(m_spec).property(QString::fromLatin1(key)).toVariant();
        return m_spec->property(key);
    };
    const auto h = start.isValid() && end.isValid() ? QVariant() : read("horizontalPadding");
    const auto v = top.isValid() && bottom.isValid() ? QVariant() : read(vertical);
    return {{QStringLiteral("start"), start.isValid() ? start : h}, {QStringLiteral("top"), top.isValid() ? top : v},
            {QStringLiteral("end"), end.isValid() ? end : h}, {QStringLiteral("bottom"), bottom.isValid() ? bottom : v}};
}

QVariantMap FieldDefaults::contentPaddingWithLabel(const QVariant &start, const QVariant &top,
                                                   const QVariant &end, const QVariant &bottom) const
{
    return padding("verticalPadding", start, top, end, bottom);
}

QVariantMap FieldDefaults::contentPaddingWithoutLabel(const QVariant &start, const QVariant &top,
                                                      const QVariant &end, const QVariant &bottom) const
{
    return padding("inputPadding", start, top, end, bottom);
}

TextFieldDefaults::TextFieldDefaults(QObject *parent) : FieldDefaults(parent)
{
    watch("filledShape", SIGNAL(shapeChanged()));
    watch("outlineWidth", SIGNAL(unfocusedIndicatorThicknessChanged()));
    watch("focusedOutlineWidth", SIGNAL(focusedIndicatorThicknessChanged()));
}

QVariant TextFieldDefaults::shape() const
{
    const qreal radius = metric("filledShape");
    return QVariantMap{{QStringLiteral("topStart"), radius}, {QStringLiteral("topEnd"), radius},
                       {QStringLiteral("bottomEnd"), 0}, {QStringLiteral("bottomStart"), 0}};
}

TextFieldColors *TextFieldDefaults::colors(const QVariantMap &overrides) const
{
    return style::make<TextFieldColors>(overrides);
}

TextFieldColors *TextFieldDefaults::tonalColors(const QVariantMap &overrides) const
{
    auto *value = new TextFieldColors(TextFieldColors::Variant::TonalFilled);
    style::apply(value, overrides);
    return value;
}

} // namespace md3e
