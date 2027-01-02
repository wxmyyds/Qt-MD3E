#pragma once

#include "Appearance.h"
#include "ThemeController.h"

#include <QMetaProperty>
#include <QPointer>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

namespace md3e::style {

// The object returned by a defaults factory is independent of every other
// control. A property write pins that field, even when its value is unchanged.
template<typename T> class Value {
  public:
    const T &get() const { return m_value; }
    bool assign(const T &value)
    {
        m_explicit = true;
        return update(value);
    }
    bool followsTheme() const { return !m_explicit; }
    bool update(const T &value)
    {
        if (m_value == value)
            return false;
        m_value = value;
        return true;
    }

  private:
    T m_value{};
    bool m_explicit = false;
};

QColor tint(const QColor &surface, const QColor &overlay);
void apply(QObject *object, const QVariantMap &values);
void copyProperties(const QObject *from, QObject *to, const QVariantMap &overrides);

template<typename T> T *make(const QVariantMap &overrides = {})
{
    auto *object = new T;
    apply(object, overrides);
    return object;
}

} // namespace md3e::style
