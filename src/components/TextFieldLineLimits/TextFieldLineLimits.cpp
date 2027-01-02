#include "TextFieldLineLimits.h"

#include <QJSEngine>
#include <cmath>
#include <limits>

namespace md3e {
namespace {

bool isLineCount(const QVariant &value)
{
    // Converting directly to int would silently accept strings, booleans and fractions.
    switch (value.typeId()) {
    case QMetaType::Int:
    case QMetaType::UInt:
    case QMetaType::LongLong:
    case QMetaType::ULongLong:
    case QMetaType::Float:
    case QMetaType::Double: {
        const double n = value.toDouble();
        return n >= 1 && n <= std::numeric_limits<int>::max() && std::trunc(n) == n;
    }
    default:
        return false;
    }
}

} // namespace

QVariantMap TextFieldLineLimits::multiLine(const QVariant &minimum, const QVariant &maximum) const
{
    if (!isLineCount(minimum) || !isLineCount(maximum) || minimum.toInt() > maximum.toInt()) {
        const auto message = QStringLiteral("Expected 1 <= minHeightInLines <= maxHeightInLines <= 2147483647");
        if (auto *engine = qjsEngine(this))
            engine->throwError(QJSValue::RangeError, message);
        else
            qWarning().noquote() << message;
        return {};
    }
    return {{QStringLiteral("minHeightInLines"), minimum.toInt()},
            {QStringLiteral("maxHeightInLines"), maximum.toInt()}};
}

} // namespace md3e
