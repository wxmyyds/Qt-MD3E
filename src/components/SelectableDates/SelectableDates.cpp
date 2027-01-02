#include "SelectableDates.h"

#include <QJSEngine>
#include <QMetaMethod>

namespace md3e {

SelectableDates::SelectableDates(QObject *parent) : QObject(parent) {}

void SelectableDates::setIsSelectableDateFn(const QJSValue &value)
{
    if (m_dateFn.strictlyEquals(value))
        return;
    m_dateFn = value;
    emit isSelectableDateFnChanged();
}

void SelectableDates::setIsSelectableYearFn(const QJSValue &value)
{
    if (m_yearFn.strictlyEquals(value))
        return;
    m_yearFn = value;
    emit isSelectableYearFnChanged();
}

bool SelectableDates::isSelectableDate(double utcTimeMillis) const
{
    return test("isSelectableDate", m_dateFn, utcTimeMillis);
}

bool SelectableDates::isSelectableYear(int year) const
{
    return test("isSelectableYear", m_yearFn, year);
}

bool SelectableDates::test(const char *name, const QJSValue &callback, const QJSValue &argument) const
{
    auto *engine = qjsEngine(this);
    QJSValue receiver;
    QJSValue predicate = callback;
    if (engine) {
        // Read the callback through the QML receiver so a binding which calls the
        // predicate is re-evaluated when the host replaces that callback.
        receiver = engine->toScriptValue(const_cast<SelectableDates *>(this));
        const auto *meta = metaObject();
        bool overridden = false;
        for (int i = meta->methodCount() - 1; i >= staticMetaObject.methodCount(); --i) {
            const QMetaMethod method = meta->method(i);
            if (method.name() == name && method.parameterCount() == 1) {
                overridden = true;
                break;
            }
        }
        // A QML subclass can also implement the public predicate as a method.
        const QString methodName = QString::fromLatin1(name);
        predicate = receiver.property(overridden ? methodName : methodName + QStringLiteral("Fn"));
    }
    if (!predicate.isCallable())
        return true;
    const QJSValue result = predicate.callWithInstance(receiver, {argument});
    if (result.isError()) {
        if (engine)
            engine->throwError(result);
        return false;
    }
    return result.toBool();
}

} // namespace md3e
