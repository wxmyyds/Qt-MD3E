#include "DropdownMenuPopupPositionProvider.h"
#include "Appearance.h"
#include <QQmlEngine>
#include <cmath>

namespace md3e {
namespace {
qreal rounded(qreal value) { return std::floor(value + .5); }

qreal fit(const QList<qreal> &candidates, qreal delta, qreal window, qreal extent, qreal margin)
{
    const qreal limit = window - extent - margin;
    if (limit <= margin)
        return rounded((window - extent) / 2);
    qreal value = 0;
    for (qreal candidate : candidates) {
        value = rounded(candidate) + delta;
        if (value >= margin && value <= limit)
            return value;
    }
    return candidates.isEmpty() ? 0 : qBound(margin, value, limit);
}

qreal pivot(qreal start, qreal end, qreal origin, qreal extent)
{
    if (origin >= end)
        return 0;
    if (origin + extent <= start)
        return 1;
    const auto center = std::floor((qMax(start, origin) + qMin(end, origin + extent)) / 2);
    return extent > 0 ? (center - origin) / extent : 0;
}
} // namespace

DropdownMenuPopupPositionProvider::DropdownMenuPopupPositionProvider(QObject *parent) : QObject(parent), m_margin(Appearance::token("menu.edge").toReal())
{
    m_position.update(1);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, [this] {
        const auto margin = Appearance::token("menu.edge").toReal();
        if (!m_customMargin && m_margin != margin) {
            m_margin = margin;
            emit changed();
        }
    });
}

void DropdownMenuPopupPositionProvider::setPosition(const QVariant &value)
{
    if (m_position.assign(this, value, &DropdownMenuPopupPositionProvider::changed))
        emit changed();
}

void DropdownMenuPopupPositionProvider::setOffset(QPointF offset)
{
    if (m_offset == offset)
        return;
    m_offset = offset;
    emit changed();
}

void DropdownMenuPopupPositionProvider::setHorizontalMargin(qreal margin)
{
    m_customMargin = true;
    if (m_margin == margin)
        return;
    m_margin = margin;
    emit changed();
}

QPointF DropdownMenuPopupPositionProvider::calculatePosition(QRectF anchor, QSizeF screen, int direction, QSizeF size)
{
    return calculate(anchor, screen, direction, size, {});
}

QPointF DropdownMenuPopupPositionProvider::calculate(QRectF anchor, QSizeF screen, int direction, QSizeF size,
                                                   const std::function<bool()> &active)
{
    const bool rtl = direction == Qt::RightToLeft;
    const qreal w = size.width(), h = size.height();
    const qreal left = anchor.left(), right = anchor.right(), top = anchor.top(), bottom = anchor.bottom();
    QList<qreal> xs, ys;
    const auto current = position();
    if (auto *custom = current.value<QObject *>()) {
        const QPointer<DropdownMenuPopupPositionProvider> self(this);
        const QPointer<QObject> anchorPosition(custom);
        auto *engine = qmlEngine(custom);
        if (!engine)
            return {};
        const auto scope = engine->toScriptValue(QVariantMap{{QStringLiteral("anchorBounds"), anchor},
            {QStringLiteral("windowSize"), screen}, {QStringLiteral("layoutDirection"), direction}, {QStringLiteral("menuSize"), size}});
        const auto candidates = [&](const char *method, QList<qreal> &values) {
            auto callback = custom->property(method).value<QJSValue>();
            const auto result = callback.callWithInstance(engine->newQObject(custom), {scope});
            if (result.isError()) {
                engine->throwError(result);
                return false;
            }
            const auto list = result.toVariant().toList();
            for (const auto &value : list)
                values << value.toReal();
            // A candidate callback can detach the provider or replace its anchor.
            return self && anchorPosition && position() == current && (!active || active());
        };
        if (!candidates("xCandidates", xs) || !candidates("yCandidates", ys))
            return {};
    } else {
        enum { Above, Below, Left, Right, Start, End };
        const int side = current.isNull() ? Below : current.toInt();
        if (side == Above || side == Below) {
            xs = rtl ? QList<qreal>{right - w, left} : QList<qreal>{left, right - w};
            ys = side == Above ? QList<qreal>{top - h, bottom} : QList<qreal>{bottom, top - h};
            ys << top - rounded(h / 2);
        } else {
            const bool toLeft = side == Left || side == (rtl ? End : Start);
            xs = toLeft ? QList<qreal>{left - w, right} : QList<qreal>{right, left - w};
            ys = {top, bottom - h};
        }
        xs << (left + right < screen.width() ? 0 : screen.width() - w);
        ys << (top + bottom < screen.height() ? 0 : screen.height() - h);
    }
    const qreal x = fit(xs, rounded(m_offset.x()) * (rtl ? -1 : 1), screen.width(), w, m_margin);
    const qreal y = fit(ys, rounded(m_offset.y()), screen.height(), h, Appearance::token("menu.verticalMargin").toReal());
    const QPointF origin(pivot(left, right, x, w), pivot(top, bottom, y, h));
    if (m_origin != origin) {
        m_origin = origin;
        emit transformOriginChanged();
    }
    return {x, y};
}
} // namespace md3e
