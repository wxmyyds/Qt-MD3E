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
            if (!engine)
                engine = qjsEngine(host);
            if (engine)
                handle = engine->newQObject(object);
        }
        m_handle = std::move(handle);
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

} // namespace md3e::button
