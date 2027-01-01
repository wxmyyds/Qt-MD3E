#include "SearchBarWidth.h"

#include <QJSEngine>

namespace md3e {

QVariant SearchBarWidth::adaptive(const QJSValue &maxWidth) const
{
    auto *engine = qjsEngine(this);
    const qreal width = maxWidth.isUndefined() ? qInf() : maxWidth.isNumber() ? maxWidth.toNumber() : qQNaN();
    if (!(width > 0)) {
        if (engine)
            engine->throwError(QJSValue::RangeError, QStringLiteral("maxWidth must be positive"));
        return {};
    }
    const QVariantMap policy{{QStringLiteral("maxWidth"), width}};
    if (!engine)
        return policy;
    // Preserve the immutable object contract at the QML boundary. Native
    // callers receive a value copy and do not need a JavaScript engine.
    auto freeze = engine->globalObject().property(QStringLiteral("Object")).property(QStringLiteral("freeze"));
    return QVariant::fromValue(freeze.call({engine->toScriptValue(policy)}));
}

} // namespace md3e
