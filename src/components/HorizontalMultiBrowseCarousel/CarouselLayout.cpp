#include "CarouselBase.h"

#include <QScopedValueRollback>
#include <cmath>
#include <limits>

namespace md3e {

CarouselBase::Arrangement CarouselBase::fitItems(qreal width) const
{
    const Arrangement one{qMax(1., width)};
    const qreal gap = qMax(0., m_spacing);
    if (width <= 0)
        return one;
    if (m_mode == Uncontained) {
        const qreal size = qMax(1., qMin(width, m_preferred));
        const int count = qMax(1, int(std::floor((width + gap) / (size + gap))));
        return {size, 0, 0, count};
    }
    if (m_count <= 1)
        return one;
    const bool hero = m_mode == CenteredHero;
    const qreal target = m_preferred > 0 ? qMin(width, m_preferred) : width;
    const qreal minimum = qMax(1., m_minSmall);
    const qreal maximum = qMax(minimum, m_maxSmall);
    int previews = hero && m_count >= 3 ? 2 : 1;
    if (width < minimum * (hero ? previews + 1.25 : 2))
        previews = 0;
    const qreal mediumTarget = (target + qBound(minimum, target / 3, maximum)) / 2;
    const qreal reserve = hero ? previews * minimum : previews * maximum + mediumTarget;
    const int maxLarge = int(qMin<qreal>(m_count, std::ceil(width / target)));
    const int minLarge = int(qBound<qreal>(1, std::floor((width - reserve) / target), maxLarge));

    // Preview widths flex first. A medium keyline can then donate or absorb
    // up to ten percent of its width before resizing the focal items.
    Arrangement best = one;
    qreal bestCost = std::numeric_limits<qreal>::infinity();
    for (int s : {previews, 0}) {
        int priority = 0;
        for (int l = maxLarge; l >= minLarge; --l) {
            for (int m = hero ? 0 : 1; m >= 0; --m) {
                if (l > m_count - m - s)
                    continue;
                ++priority;
                const qreal space = width - (l + m + s - 1) * gap;
                const qreal small = s ? qBound(minimum, (space - l * target - m * mediumTarget) / s, maximum) : 0;
                qreal large = (space - (s + m * .5) * small) / (l + m * .5);
                qreal medium = m ? (large + small) / 2 : 0;
                if (m && medium > 0) {
                    const qreal flex = medium * .1;
                    const qreal adjust = qBound(-flex, (target - large) * l, flex);
                    medium -= adjust;
                    large += adjust / l;
                }
                if (large <= small || (m && (medium >= large || medium <= small)))
                    continue;
                const qreal cost = priority * qAbs(large - target);
                if (cost < bestCost) {
                    bestCost = cost;
                    best = {large, medium, small, l, m, s};
                }
            }
        }
        if (std::isfinite(bestCost) || !s)
            break;
    }
    return best;
}

void CarouselBase::layout()
{
    if (!isComponentComplete())
        return;
    if (m_layoutActive) {
        m_layoutDirty = true;
        return;
    }
    QScopedValueRollback<bool> guard(m_layoutActive, true);
    do {
        m_layoutDirty = false;
        setImplicitSize(qMax(200., (m_preferred > 0 ? m_preferred : m_defaultWidth)
                                    + m_insets.left() + m_insets.right()),
                        m_defaultHeight + m_insets.top() + m_insets.bottom());
        m_view->setPosition({m_rtl ? m_insets.right() : m_insets.left(), m_insets.top()});
        m_view->setSize({qMax(0., width() - m_insets.left() - m_insets.right()),
                         qMax(0., height() - m_insets.top() - m_insets.bottom())});
        const int oldCount = m_count;
        m_count = m_state ? m_state->count() : 0;
        m_arrangement = fitItems(m_view->width());
        const auto &a = m_arrangement;
        const qreal gap = qMax(0., m_spacing);
        m_step = qMax(1., a.large + gap);
        m_maxScroll = qMax(0., m_count * m_step - gap - m_view->width());
        QList<qreal> previews(a.smallCount, a.small);
        if (a.mediumCount)
            previews.append(a.medium);
        m_center = m_mode == CenteredHero && previews.size() == 2 ? 1 : 0;
        m_run = qMax(0, m_count - a.largeCount - int(previews.size()));
        m_last = m_mode == Uncontained ? int(std::ceil(m_maxScroll / m_step)) : m_run + int(previews.size());

        // Cache one row for each edge transition. The entire central run
        // repeats the same row, independent of the size of the data source.
        m_rows.clear();
        qreal shift = 0;
        for (int leading = 0; leading <= previews.size(); ++leading) {
            Row row;
            row.shift = shift;
            const auto append = [&](qreal size) {
                row.lines.append({row.end, size});
                row.end += size + gap;
            };
            for (int i = 0; i < leading; ++i)
                append(previews.at(i));
            if (m_mode != Uncontained) {
                for (int i = 0; i < a.largeCount; ++i)
                    append(a.large);
            }
            for (int i = int(previews.size()) - 1; i >= leading; --i)
                append(previews.at(i));
            m_rows.append(row);
            if (leading < previews.size())
                shift += a.large - previews.at(leading);
        }
        const bool retarget = oldCount != m_count && m_requested >= 0
            && m_animation.state() == QAbstractAnimation::Running;
        const int selected = retarget ? qBound(0, m_requested, qMax(0, m_count - 1))
                                      : m_state ? m_state->currentItem() : 0;
        positionAt(selected, false);
        emit arrangementChanged();
    } while (m_layoutDirty);
}

qreal CarouselBase::offsetAt(int stop) const
{
    if (stop <= 0)
        return 0;
    if (stop >= m_last)
        return m_maxScroll;
    if (m_mode == Uncontained)
        return stop * m_step;
    const int first = qBound(0, stop - m_center, m_run);
    return first * m_step + m_rows.at(stop - first).shift;
}

qreal CarouselBase::pageAt(qreal offset) const
{
    if (offset <= 0 || !m_last)
        return 0;
    if (offset >= m_maxScroll)
        return m_last;
    if (m_mode == Uncontained) {
        const qreal lastStart = (m_last - 1) * m_step;
        return offset < lastStart ? offset / m_step : m_last - 1 + (offset - lastStart) / (m_maxScroll - lastStart);
    }
    const qreal relative = (offset - m_rows.at(m_center).shift) / m_step;
    if (relative >= 0 && relative < m_run)
        return m_center + relative;
    for (int i = relative < 0 ? 0 : m_run + m_center; i < m_last; ++i) {
        const qreal next = offsetAt(i + 1);
        if (offset < next) {
            const qreal previous = offsetAt(i);
            return i + (offset - previous) / (next - previous);
        }
    }
    return m_last;
}

int CarouselBase::stopForItem(int item) const
{
    const int tail = qMin(m_run + m_center, qMax(0, m_last - 1));
    return qMax(qBound(0, item, tail), item - (m_count - 1 - m_last));
}

int CarouselBase::itemAt(int stop) const
{
    // Multiple items may be fully visible at a shared stop. Preserve a
    // keyboard/programmatic choice without inventing extra scroll distance.
    if (m_requested >= 0 && m_requested < m_count && stopForItem(m_requested) == stop)
        return m_requested;
    if (stop <= 0)
        return 0;
    return stop > m_run + m_center || stop == m_last ? stop + (m_count - 1 - m_last) : stop;
}

CarouselBase::Line CarouselBase::line(int row, int index) const
{
    const auto &r = m_rows.at(row);
    const qreal anchor = qMin(m_anchor, m_arrangement.large);
    const qreal stride = anchor + qMax(0., m_spacing);
    if (index < 0)
        return {index * stride, anchor};
    if (index >= r.lines.size())
        return {r.end + (index - r.lines.size()) * stride, anchor};
    return r.lines.at(index);
}

CarouselBase::Line CarouselBase::metrics(int index) const
{
    if (m_mode == Uncontained || m_rows.isEmpty())
        return {index * m_step - m_offset, m_arrangement.large};
    const int stop = int(m_page);
    const int first = qBound(0, stop - m_center, m_run);
    const int row = stop - first;
    const qreal fraction = m_page - stop;
    const Line before = line(row, index - first);
    if (!fraction)
        return before;
    const bool shift = row < m_center || first == m_run;
    const Line after = line(row + int(shift), index - first - int(!shift));
    return {before.x + (after.x - before.x) * fraction, before.size + (after.size - before.size) * fraction};
}

QVariantMap CarouselBase::arrangement() const
{
    const auto &a = m_arrangement;
    return {{"large", a.large}, {"medium", a.medium}, {"small", a.small},
            {"largeCount", a.largeCount}, {"mediumCount", a.mediumCount}, {"smallCount", a.smallCount}};
}

QVariantMap CarouselBase::_itemMetrics(int index) const
{
    const auto result = metrics(index);
    return {{"x", result.x}, {"visibleWidth", result.size}};
}

} // namespace md3e
