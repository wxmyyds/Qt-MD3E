#pragma once

#include <QJSValue>
#include <QMetaProperty>
#include <QPointer>
#include <QQmlInfo>
#include <QQmlProperty>
#include <QQuickItem>

namespace md3e::button {

// Defaults factories do not require a QQmlEngine. A called factory returns a
// new object; only these private defaults, never a caller's value, are adopted.
template<typename Defaults> Defaults &defaults()
{
    return *Defaults::instance();
}

template<typename T> T *adopt(T *object, QObject *parent)
{
    object->setParent(parent);
    return object;
}

inline void invoke(QObject *host, QJSValue callback, const QJSValueList &args = {})
{
    if (!callback.isCallable())
        return;
    // The callback may destroy its host or replace the callback itself.
    const QPointer<QObject> guard(host);
    const auto result = callback.call(args);
    if (guard && result.isError())
        qmlWarning(guard) << result.toString();
}

inline QVariant value(const QVariant &v)
{
    return v.metaType() == QMetaType::fromType<QJSValue>() ? v.value<QJSValue>().toVariant() : v;
}

inline QVariant field(const QVariant &spec, const char *key)
{
    if (auto *object = spec.value<QObject *>())
        return object->property(key);
    return spec.toMap().value(QString::fromLatin1(key));
}

inline QMarginsF padding(const QVariant &spec)
{
    return {field(spec, "start").toReal(), field(spec, "top").toReal(),
            field(spec, "end").toReal(), field(spec, "bottom").toReal()};
}

// A specification may be either a snapshot (QVariantMap) or a live Qt object.
// Keep precisely the notifications that can affect the consumer's result.
inline void observe(QObject *old, QObject *current, std::initializer_list<const char *> fields,
                    QObject *receiver, const char *slot)
{
    if (old)
        QObject::disconnect(old, nullptr, receiver, slot);
    if (current) {
        for (auto *name : fields)
            QQmlProperty(current, QString::fromLatin1(name)).connectNotifySignal(receiver, slot);
    }
}

inline void clearConnections(QList<QMetaObject::Connection> &connections)
{
    for (const auto &connection : std::as_const(connections))
        QObject::disconnect(connection);
    connections.clear();
}

// Observe only the chain up to the nearest host supplying a color. A wrapper
// or slot can be reparented without the button itself changing parent.
inline QObject *colorHost(QQuickItem *start, bool acceptContentColor,
                          QList<QMetaObject::Connection> &connections, QObject *receiver,
                          const char *ancestorsSlot, const char *colorsSlot)
{
    clearConnections(connections);
    const auto listen = [&](QObject *object, const char *field, const char *slot) {
        const auto *meta = object->metaObject();
        const auto property = meta->property(meta->indexOfProperty(field));
        if (property.hasNotifySignal()) {
            auto method = receiver->metaObject()->indexOfSlot(slot);
            connections.append(QObject::connect(object, property.notifySignal(), receiver,
                                                receiver->metaObject()->method(method)));
        }
    };
    for (auto *item = start; item; item = item->parentItem()) {
        listen(item, "parent", ancestorsSlot);
        const auto palette = item->property("_toolbarPalette");
        if (palette.isValid()) {
            listen(item, "_toolbarPalette", ancestorsSlot);
            if (auto *host = palette.value<QObject *>()) {
                for (auto *name : {"contentColor", "selectedContentColor", "selectedContainerColor"})
                    listen(host, name, colorsSlot);
                return host;
            }
            if (!acceptContentColor)
                break;
        }
        if (acceptContentColor && item->property("contentColor").isValid()) {
            listen(item, "contentColor", colorsSlot);
            return item;
        }
    }
    return nullptr;
}

inline void positionRow(QQuickItem *row, const QSizeF &size, const QMarginsF &padding, bool mirrored)
{
    const qreal space = size.width() - padding.left() - padding.right() - row->implicitWidth();
    row->setPosition({(mirrored ? padding.right() : padding.left()) + qMax<qreal>(0, space / 2),
                      qreal(qRound((size.height() - row->implicitHeight()) / 2))});
}

} // namespace md3e::button
