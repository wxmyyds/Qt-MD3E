#include "SliderTrack.h"

#include "../Button/ButtonDrawing.h"
#include "../Slider/SliderGeometry.h"

#include <algorithm>
#include <QPainter>
#include <QQuickPaintedItem>

namespace md3e {

struct TrackSegment {
    qreal start = 0, end = 0, left = 0, right = 0;
    qreal length() const { return end - start; }
    bool contains(qreal point) const { return length() > 0 && point >= start && point <= end; }
    QVariant asVariant() const
    {
        if (length() <= 0)
            return QVariant::fromValue(nullptr);
        return QVariantMap{{"start", start}, {"end", end}, {"rStart", left}, {"rEnd", right}};
    }
};

// Frame data is sampled on the GUI thread. Painting never reads the live
// state, palette, or theme from the scene-graph thread.
class SliderTrackCanvas final : public QQuickPaintedItem {
  public:
    using QQuickPaintedItem::QQuickPaintedItem;
    TrackSegment leading, active, trailing;
    QList<qreal> stops, activeDots, inactiveDots;
    QColor activeColor, inactiveColor, activeTick, inactiveTick;
    qreal dotSize = 0;
    bool vertical = false, reverse = false;

    void paint(QPainter *p) override
    {
        p->setRenderHint(QPainter::Antialiasing);
        const qreal cross = vertical ? width() : height();
        if (vertical)
            p->setTransform(QTransform(0, 1, 1, 0, 0, 0), true);
        if (reverse) {
            p->translate(vertical ? height() : width(), 0);
            p->scale(-1, 1);
        }
        const auto fill = [&](const TrackSegment &s, const QColor &color) {
            if (s.length() > .5)
                p->fillPath(button::outline({s.start, 0, s.length(), cross}, {s.left, s.right, s.right, s.left}), color);
        };
        fill(leading, inactiveColor);
        fill(trailing, inactiveColor);
        fill(active, activeColor);
        p->setPen(Qt::NoPen);
        const auto dots = [&](const QList<qreal> &positions, const QColor &color) {
            p->setBrush(color);
            for (const qreal pos : positions)
                p->drawEllipse(QPointF(pos, cross / 2), dotSize / 2, dotSize / 2);
        };
        dots(stops, activeColor);
        dots(activeDots, activeTick);
        dots(inactiveDots, inactiveTick);
    }
};

SliderTrack::SliderTrack(QQuickItem *parent)
    : SliderPart(parent), m_canvas(new SliderTrackCanvas(this)), m_symbol(makeSymbol())
{
    m_canvas->setObjectName(QStringLiteral("sliderTrackCanvas"));
    m_symbol->setObjectName(QStringLiteral("sliderInsetIcon"));
    connect(this, &SliderPart::sliderSizeChanged, this, &SliderTrack::refresh);
    connect(this, &SliderPart::paletteChanged, this, &SliderTrack::refresh);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SliderTrack::refreshTokens);
    refreshTokens();
}

void SliderTrack::setSliderState(SliderState *value)
{
    if (m_single == value)
        return;
    if (m_single)
        disconnect(m_single, nullptr, this, nullptr);
    m_single = value;
    if (value) {
        for (const auto signal : {&SliderState::coercedValueAsFractionChanged, &SliderState::_verticalChanged,
                                  &SliderState::_reverseVerticalChanged, &SliderState::_thumbWidthChanged,
                                  &SliderState::_thumbHeightChanged, &SliderState::_visualFocusChanged})
            connect(value, signal, this, &SliderTrack::refresh);
        connect(value, &SliderScale::_rtlChanged, this, &SliderTrack::refresh);
        connect(value, &SliderScale::stepsChanged, this, &SliderTrack::refresh);
        connect(value, &QObject::destroyed, this, [this] { refresh(); emit sliderStateChanged(); });
    }
    refresh();
    emit sliderStateChanged();
}

void SliderTrack::setRangeSliderState(RangeSliderState *value)
{
    if (m_range == value)
        return;
    if (m_range)
        disconnect(m_range, nullptr, this, nullptr);
    m_range = value;
    if (value) {
        for (const auto signal : {&RangeSliderState::coercedStartValueAsFractionChanged,
                                  &RangeSliderState::coercedEndValueAsFractionChanged,
                                  &RangeSliderState::_startThumbWidthChanged, &RangeSliderState::_endThumbWidthChanged,
                                  &RangeSliderState::_startVisualFocusChanged, &RangeSliderState::_endVisualFocusChanged})
            connect(value, signal, this, &SliderTrack::refresh);
        connect(value, &SliderScale::_rtlChanged, this, &SliderTrack::refresh);
        connect(value, &SliderScale::stepsChanged, this, &SliderTrack::refresh);
        connect(value, &QObject::destroyed, this, [this] { refresh(); emit rangeSliderStateChanged(); });
    }
    refresh();
    emit rangeSliderStateChanged();
}

void SliderTrack::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size())
        refresh();
}

void SliderTrack::refreshTokens()
{
    const qreal gap = Appearance::token("slider.handleGap").toReal();
    const qreal inner = Appearance::token("slider.innerCorner").toReal();
    if (!m_customGap && m_gap != gap) {
        m_gap = gap;
        emit thumbTrackGapSizeChanged();
    }
    if (!m_customInner && m_inner != inner) {
        m_inner = inner;
        emit trackInsideCornerSizeChanged();
    }
    refresh();
}

void SliderTrack::refresh()
{
    auto &frame = *m_canvas;
    const auto *scale = m_range ? static_cast<SliderScale *>(m_range.data()) : m_single.data();
    frame.vertical = !m_range && m_single && m_single->vertical();
    frame.reverse = frame.vertical ? m_single->reverseVertical() : scale && scale->rtl();
    const qreal thickness = slider::metric("slider.trackHeights", sliderSize());
    const qreal preferred = Appearance::token("slider.defaultLength").toReal();
    setImplicitSize(frame.vertical ? thickness : preferred, frame.vertical ? preferred : thickness);
    frame.setSize(size());
    const qreal length = frame.vertical ? height() : width();
    const qreal cross = frame.vertical ? width() : height();
    const qreal outer = m_outer < 0 ? slider::metric("slider.trackCorners", sliderSize()) : m_outer;
    const qreal c = qMin(outer, cross / 2), inner = qMin(m_inner, cross / 2);
    const bool cornerChange = c != m_corner;
    m_corner = c;
    m_center = length / 2;
    const bool discrete = scale && scale->steps() > 0;
    const qreal start = slider::position(length, c, discrete, m_range ? m_range->coercedStartValueAsFraction() : 0);
    m_end = slider::position(length, c, discrete, m_range ? m_range->coercedEndValueAsFraction()
                                                          : m_single ? m_single->coercedValueAsFraction() : 0);
    const qreal focusPad = Appearance::token("slider.focusGap").toReal() - Appearance::token("slider.handleGap").toReal();
    const auto gap = [&](qreal span, bool focus) { return m_gap > 0 ? span / 2 + m_gap + (focus ? focusPad : 0) : 0; };
    const qreal startGap = m_range ? gap(m_range->startThumbWidth(), m_range->startVisualFocus()) : 0;
    const qreal span = m_single ? (frame.vertical ? m_single->thumbHeight() : m_single->thumbWidth())
                               : Appearance::token("slider.handleWidth").toReal();
    m_endGap = m_range ? gap(m_range->endThumbWidth(), m_range->endVisualFocus()) : gap(span, m_single && m_single->visualFocus());
    frame.leading = frame.active = frame.trailing = {};
    frame.stops.clear();
    frame.activeDots.clear();
    frame.inactiveDots.clear();
    frame.dotSize = Appearance::token("slider.stopSize").toReal();
    frame.activeColor = colors() ? colors()->resolvedTrackColor(isEnabled(), true) : QColor();
    frame.inactiveColor = colors() ? colors()->resolvedTrackColor(isEnabled(), false) : QColor();
    frame.activeTick = colors() ? colors()->resolvedTickColor(isEnabled(), true) : QColor();
    frame.inactiveTick = colors() ? colors()->resolvedTickColor(isEnabled(), false) : QColor();
    if (length > 0 && cross > 0) {
        const bool centered = !m_range && m_centered;
        const bool split = m_range || centered;
        const qreal edgeLimit = discrete || !split ? c : 0;
        const qreal lead = m_range ? start - startGap : qMin(m_end - m_endGap, m_center);
        const qreal trail = centered ? qMax(m_end + m_endGap, m_center) : m_end + m_endGap;
        if (split && lead > edgeLimit)
            frame.leading = {0, lead, c, inner};
        if (length - trail > edgeLimit)
            frame.trailing = {trail, length, inner, c};
        const qreal from = m_range ? start + startGap : centered ? (m_end < m_center ? m_end + m_endGap : m_center) : 0;
        const qreal to = centered && m_end <= m_center ? m_center : m_end - m_endGap;
        if (to - from > (m_range ? (discrete ? inner : 0) : centered ? .5 : c))
            frame.active = {from, to, split ? inner : c, inner};
        if (m_stops) {
            const qreal radius = frame.dotSize / 2;
            const qreal inset = qMax(c, Appearance::token("slider.stopInset").toReal() + radius);
            if (frame.leading.length() >= inset + radius)
                frame.stops.append(inset);
            if (frame.trailing.length() >= inset + radius)
                frame.stops.append(length - inset);
        }
    }

    const qreal icon = slider::metric("slider.iconSizes", sliderSize());
    const qreal pad = slider::metric("slider.iconPaddings", sliderSize());
    const bool allowed = !m_range && !m_centered && !m_iconText.isEmpty() && icon > 0;
    const bool onActive = allowed && frame.active.length() >= icon + 2 * pad;
    const bool showIcon = onActive || (allowed && frame.trailing.length() >= icon + 2 * pad);
    const qreal iconCenter = onActive ? frame.active.end - pad - icon / 2 : frame.trailing.start + pad + icon / 2;
    const qreal iconStart = (frame.reverse ? length - iconCenter : iconCenter) - icon / 2;
    m_symbol->setVisible(showIcon);
    m_symbol->setProperty("text", m_iconText);
    m_symbol->setProperty("iconSize", icon);
    m_symbol->setProperty("fill", int(m_filled));
    m_symbol->setProperty("color", onActive ? frame.activeTick : frame.inactiveTick);
    m_symbol->setPosition(frame.vertical ? QPointF((cross - icon) / 2, iconStart) : QPointF(iconStart, (cross - icon) / 2));
    if (discrete && m_ticks && length > 0 && cross > 0) {
        const qreal inset = length > 2 * c ? c : 0;
        for (const qreal fraction : scale->tickFractions()) {
            const qreal at = inset + (length - 2 * inset) * fraction;
            if ((m_range && qAbs(at - start) < startGap + frame.dotSize / 2)
                || qAbs(at - m_end) < m_endGap + frame.dotSize / 2
                || (showIcon && qAbs(at - iconCenter) < (icon + frame.dotSize) / 2))
                continue;
            if (std::any_of(frame.stops.cbegin(), frame.stops.cend(), [&](qreal stop) { return qAbs(at - stop) < frame.dotSize; }))
                continue;
            if (frame.active.contains(at))
                frame.activeDots.append(at);
            else if (frame.leading.contains(at) || frame.trailing.contains(at))
                frame.inactiveDots.append(at);
        }
    }
    frame.update();
    if (cornerChange)
        emit cornerChanged();
    emit segmentsChanged();
}

QVariantMap SliderTrack::segments() const
{
    QVariantList stops;
    for (qreal pos : std::as_const(m_canvas->stops))
        stops.append(QVariantMap{{"pos", pos}});
    return {{"leadInactive", m_canvas->leading.asVariant()}, {"active", m_canvas->active.asVariant()},
            {"trailInactive", m_canvas->trailing.asVariant()}, {"stops", stops}};
}

void SliderTrack::resetThumbTrackGapSize() { m_customGap = false; refreshTokens(); }
void SliderTrack::resetTrackInsideCornerSize() { m_customInner = false; refreshTokens(); }

void SliderTrack::setCentered(bool value)
{
    if (m_centered == value)
        return;
    m_centered = value;
    refresh();
    emit centeredChanged();
}

void SliderTrack::setThumbTrackGapSize(qreal value)
{
    m_customGap = true;
    if (m_gap == value)
        return;
    m_gap = value;
    refresh();
    emit thumbTrackGapSizeChanged();
}

void SliderTrack::setTrackInsideCornerSize(qreal value)
{
    m_customInner = true;
    if (m_inner == value)
        return;
    m_inner = value;
    refresh();
    emit trackInsideCornerSizeChanged();
}

void SliderTrack::setTrackCornerSize(qreal value)
{
    if (m_outer == value)
        return;
    m_outer = value;
    refresh();
    emit trackCornerSizeChanged();
}

void SliderTrack::setDrawStopIndicator(bool value)
{
    if (m_stops == value)
        return;
    m_stops = value;
    refresh();
    emit drawStopIndicatorChanged();
}

void SliderTrack::setDrawTicks(bool value)
{
    if (m_ticks == value)
        return;
    m_ticks = value;
    refresh();
    emit drawTicksChanged();
}

void SliderTrack::setInsetIcon(const QString &value)
{
    if (m_iconText == value)
        return;
    m_iconText = value;
    refresh();
    emit insetIconChanged();
}

void SliderTrack::setInsetIconFilled(bool value)
{
    if (m_filled == value)
        return;
    m_filled = value;
    refresh();
    emit insetIconFilledChanged();
}

} // namespace md3e
