#include "ColorPalette.h"
#include "ColorRoles_p.h"

#include <QMetaProperty>
#include <QQmlEngine>

#include <algorithm>
#include <iterator>
#include <utility>

namespace md3e {
namespace {

QString colorString(const QColor &color)
{
    return color.name(color.alpha() == 255 ? QColor::HexRgb : QColor::HexArgb);
}

QColor baseColor(const palette::Role &role, bool dark)
{
    return QColor(QString::fromLatin1(dark ? role.dark : role.light));
}

const QStringList &rolePropertyNames()
{
    static const QStringList names = [] {
        QStringList result;
        for (const auto &role : palette::roles)
            result.append(QString::fromLatin1(role.name));
        return result;
    }();
    return names;
}

}

ColorPalette::ColorPalette(QObject *parent) : QObject(parent)
{
    resetToDefaults(true);
}

ColorPalette *ColorPalette::instance()
{
    static ColorPalette colors(nullptr);
    return &colors;
}

ColorPalette *ColorPalette::create(QQmlEngine *, QJSEngine *)
{
    QQmlEngine::setObjectOwnership(instance(), QQmlEngine::CppOwnership);
    return instance();
}

QStringList ColorPalette::roleNamesList() { return rolePropertyNames(); }

QStringList ColorPalette::roleNames() const { return roleNamesList(); }

QColor ColorPalette::valueAt(int index) const
{
    const QColor &base = m_values.at(index);
    if (m_overrides.isEmpty())
        return base;
    return m_overrides.value(rolePropertyNames().at(index), base);
}

bool ColorPalette::hasRole(const QString &role) const
{
    return rolePropertyNames().contains(role);
}

QColor ColorPalette::color(const QString &role) const
{
    const auto index = rolePropertyNames().indexOf(role);
    if (index < 0)
        return {};
    if (auto *engine = qmlEngine(this)) {
        const int property = staticMetaObject.indexOfProperty(role.toLatin1().constData());
        engine->captureProperty(const_cast<ColorPalette *>(this), staticMetaObject.property(property));
    }
    return valueAt(index);
}

QColor ColorPalette::defaultColor(const QString &role, bool dark) const
{
    const auto index = rolePropertyNames().indexOf(role);
    return index < 0 ? QColor() : baseColor(palette::roles[index], dark);
}

bool ColorPalette::setRole(const QString &role, const QColor &color)
{
    return applyOverrides({{role, color}});
}

void ColorPalette::clearRole(const QString &role)
{
    if (!m_overrides.remove(role))
        return;
    emit overridesChanged();
    emit roleValueChanged();
    emit roleChanged(role);
}

void ColorPalette::clearOverrides()
{
    if (m_overrides.isEmpty())
        return;
    m_overrides.clear();
    emit overridesChanged();
    emit roleValueChanged();
}

QVariantMap ColorPalette::roleOverrides() const
{
    QVariantMap result;
    for (auto it = m_overrides.constBegin(); it != m_overrides.constEnd(); ++it)
        result.insert(it.key(), colorString(it.value()));
    return result;
}

bool ColorPalette::applyOverrides(const QVariantMap &input, bool *ok)
{
    if (ok)
        *ok = false;
    auto next = m_overrides;
    QStringList changed;
    for (auto it = input.constBegin(); it != input.constEnd(); ++it) {
        const QColor value = it.value().value<QColor>();
        if (!hasRole(it.key()) || !value.isValid())
            return false;
        if (next.value(it.key()) != value) {
            next.insert(it.key(), value);
            changed.append(it.key());
        }
    }
    if (ok)
        *ok = true;
    if (changed.isEmpty())
        return true;
    m_overrides.swap(next);
    emit overridesChanged();
    emit roleValueChanged();
    for (const QString &name : changed)
        emit roleChanged(name);
    return true;
}

QVariantMap ColorPalette::defaultRoles(bool dark, const QColor &seed)
{
    QVariantMap result;
    for (const auto &role : palette::roles)
        result.insert(QString::fromLatin1(role.key), colorString(baseColor(role, dark)));
    result.insert(QStringLiteral("source_color"), seed);
    return result;
}

bool ColorPalette::setBaseRoles(const QVariantMap &input, bool dark, bool resetOverrides, QObject *owner)
{
    Base base;
    if (!prepareBase(input, owner, base))
        return false;
    publishBase(std::move(base), dark, resetOverrides, owner);
    return true;
}

bool ColorPalette::prepareBase(const QVariantMap &input, QObject *owner, Base &base) const
{
    if ((m_baseOwner && m_baseOwner != owner) || input.size() != qsizetype(std::size(palette::roles)) + 1)
        return false;
    base.source = input.value(QStringLiteral("source_color")).value<QColor>();
    if (!base.source.isValid())
        return false;
    base.values.reserve(std::size(palette::roles));
    for (const auto &role : palette::roles) {
        const QColor value = input.value(QString::fromLatin1(role.key)).value<QColor>();
        if (!value.isValid())
            return false;
        base.values.append(value);
    }
    return true;
}

void ColorPalette::publishBase(Base base, bool dark, bool resetOverrides, QObject *owner)
{
    const bool modeChanged = m_dark != dark;
    const bool sourceChanged = m_sourceColor != base.source;
    const bool clear = resetOverrides && !m_overrides.isEmpty();
    if (clear)
        m_overrides.clear();
    m_baseOwner = owner;
    m_values.swap(base.values);
    m_dark = dark;
    m_sourceColor = base.source;
    if (modeChanged)
        emit darkChanged();
    if (sourceChanged)
        emit sourceColorChanged();
    if (clear)
        emit overridesChanged();
    emit roleValueChanged();
}

QVariantMap ColorPalette::roles() const
{
    QVariantMap result;
    const auto &names = rolePropertyNames();
    for (int i = 0; i < names.size(); ++i)
        result.insert(names.at(i), colorString(valueAt(i)));
    return result;
}

bool ColorPalette::resetToDefaults(bool dark)
{
    return setBaseRoles(defaultRoles(dark, QColor(QString::fromLatin1(palette::seed))), dark, true);
}

QColor ColorPalette::mix(const QColor &first, const QColor &second, qreal amount)
{
    const qreal a = std::clamp(amount, 0.0, 1.0);
    return QColor::fromRgbF(static_cast<float>(a * first.redF() + (1 - a) * second.redF()),
                            static_cast<float>(a * first.greenF() + (1 - a) * second.greenF()),
                            static_cast<float>(a * first.blueF() + (1 - a) * second.blueF()),
                            static_cast<float>(a * first.alphaF() + (1 - a) * second.alphaF()));
}

QColor ColorPalette::applyAlpha(const QColor &color, qreal alpha)
{
    return QColor::fromRgbF(color.redF(), color.greenF(), color.blueF(), std::clamp(alpha, 0.0, 1.0));
}

}
