#pragma once

#include "Appearance.h"

namespace md3e::splitbutton {

// A factory snapshot follows the theme until a caller edits that particular
// field. Connections belong to the result, never to the singleton or engine.
template<typename Values>
void followDefaults(QObject *result, const QVariantMap &initial, Values values)
{
    QObject::connect(Appearance::instance(), &Appearance::tokensChanged, result,
                     [result, values, previous = initial]() mutable {
        const auto current = values();
        for (auto it = previous.begin(); it != previous.end();) {
            const auto name = it.key().toLatin1();
            if (result->property(name.constData()) != it.value()) {
                it = previous.erase(it);
                continue;
            }
            const auto next = current.value(it.key());
            if (next != it.value()) {
                it.value() = next;
                result->setProperty(name.constData(), next);
            }
            ++it;
        }
    });
}

} // namespace md3e::splitbutton
