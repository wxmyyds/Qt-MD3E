#pragma once

#include <QJSValue>
#include <QPointer>
#include <QQmlEngine>

namespace md3e::button {

// A QPointer does not keep a parentless value returned by a QML factory alive.
// Root that existing wrapper while the property references it, without taking
// ownership, changing its parent, or creating an engine for native clients.
template<typename T> class Reference {
  public:
    Reference() = default;
    Reference(QObject *host, T *object) { set(host, object); }

    void set(QObject *host, T *object)
    {
        m_object = object;
        QJSValue handle;
        if (object && !object->parent() && QJSEngine::objectOwnership(object) == QJSEngine::JavaScriptOwnership) {
            // Nested factory values have an existing JS wrapper but no QQmlContext.
            auto *engine = qjsEngine(object);
            if (!engine && host)
                engine = qjsEngine(host);
            if (engine)
                handle = engine->newQObject(object);
        }
        m_handle = std::move(handle);
    }

    // A caller can reselect a default before deferred cleanup runs. Only
    // retire objects still owned by this control and no longer in use.
    void retireDefault(QObject *host, QObject *owner)
    {
        if (m_object && m_object->parent() == owner) {
            QMetaObject::invokeMethod(host, [this, previous = m_object, owner] {
                if (previous && previous->parent() == owner && previous != m_object)
                    delete previous.data();
            }, Qt::QueuedConnection);
        }
    }

    T *operator->() const { return m_object.data(); }
    operator T *() const { return m_object.data(); }

  private:
    QPointer<T> m_object;
    QJSValue m_handle;
};

// Shape, border and padding accept both immutable values and live objects.
// A deleted object must not survive as an unguarded pointer in a QVariant.
class Spec {
  public:
    void set(QObject *host, const QVariant &value)
    {
        auto *object = value.value<QObject *>();
        m_object.set(host, object);
        m_value = object ? QVariant::fromValue(nullptr) : value;
    }
    QObject *object() const { return m_object; }
    QVariant get() const { return object() ? QVariant::fromValue(object()) : m_value; }

  private:
    Reference<QObject> m_object;
    QVariant m_value = QVariant::fromValue(nullptr);
};

// A live style property may be inactive when its object is destroyed.
// Notify the host even if the value is not currently being rendered.
class SpecValue {
  public:
    QVariant get() const { return m_spec.get(); }
    bool followsTheme() const { return !m_explicit; }
    bool update(const QVariant &value)
    {
        if (get() == value)
            return false;
        m_spec.set(nullptr, value);
        return true;
    }
    template<typename T> bool assign(T *host, const QVariant &value, void (T::*changed)())
    {
        m_explicit = true;
        if (get() == value)
            return false;
        QObject::disconnect(m_destroyed);
        m_spec.set(host, value);
        if (auto *object = m_spec.object())
            m_destroyed = QObject::connect(object, &QObject::destroyed, host, changed);
        return true;
    }

  private:
    Spec m_spec;
    QMetaObject::Connection m_destroyed;
    bool m_explicit = false;
};

} // namespace md3e::button
