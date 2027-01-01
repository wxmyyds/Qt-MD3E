#include "TitleAppBar.h"
#include "AppBarLabel.h"
#include "../Badge/BarSurface.h"
#include "../Button/ButtonDrawing.h"

namespace md3e {
namespace {

qreal compactAlpha(qreal fraction)
{
    static const auto easing = [] {
        QEasingCurve curve(QEasingCurve::BezierSpline);
        curve.addCubicBezierSegment({0.8, 0}, {0.8, 0.15}, {1, 1});
        return curve;
    }();
    return easing.valueForProgress(fraction);
}

} // namespace

TitleAppBar::TitleAppBar(Variant variant, QQuickItem *parent)
    : BarItem(parent), m_variant(variant), m_surface(new BarSurface(this)), m_nav(new ComponentSlot(this)),
      m_tail(new ComponentSlot(this)), m_compact(createLabels(false)), m_expanded(createLabels(true)),
      m_alignment(variant == Centered ? Qt::AlignHCenter : Qt::AlignLeft)
{
    m_surface->setObjectName(QStringLiteral("appBarSurface"));
    for (auto *host : {m_nav, m_tail}) {
        connect(host, &ComponentSlot::itemChanged, this, [this, host] {
            styleIcons(host);
            relayout();
        });
        connect(host, &QQuickItem::widthChanged, this, &TitleAppBar::relayout);
        connect(host, &QQuickItem::heightChanged, this, &TitleAppBar::relayout);
    }
    connect(&m_colorAnimation, &QVariantAnimation::valueChanged, this,
            [this](const QVariant &value) { m_surface->setColor(value.value<QColor>()); });
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &TitleAppBar::refresh);
    setColors(new TopAppBarColors(this));
}

TitleAppBar::Labels TitleAppBar::createLabels(bool multiline)
{
    auto *column = new QQuickItem(this);
    column->setObjectName(multiline ? QStringLiteral("appBarExpanded") : QStringLiteral("appBarCompact"));
    Labels labels{column, new AppBarLabel(column, true, multiline), new AppBarLabel(column, false, multiline)};
    for (auto *label : {labels.title, labels.subtitle})
        connect(label, &AppBarLabel::metricsChanged, this, &TitleAppBar::relayout);
    return labels;
}

qreal TitleAppBar::Labels::measure(qreal width)
{
    const qreal titleHeight = title->measure(width);
    const qreal subtitleHeight = subtitle->measure(width);
    subtitle->setY(titleHeight);
    column->setSize({width, titleHeight + subtitleHeight});
    return column->height();
}

void TitleAppBar::Labels::expose(bool exposed)
{
    title->setExposed(exposed);
    subtitle->setExposed(exposed);
}

void TitleAppBar::componentComplete()
{
    BarItem::componentComplete();
    refresh();
    m_ready = true;
}

void TitleAppBar::setTitle(QQmlComponent *component)
{
    if (component == m_title)
        return;
    m_title = component;
    relayout();
    emit titleChanged();
}

void TitleAppBar::setSubtitle(QQmlComponent *component)
{
    if (component == m_subtitle)
        return;
    m_subtitle = component;
    refresh();
    emit subtitleChanged();
}

void TitleAppBar::setNavigationIcon(QQmlComponent *component)
{
    if (component == m_navigation)
        return;
    m_navigation = component;
    relayout();
    emit navigationIconChanged();
}

void TitleAppBar::setActions(QQmlComponent *component)
{
    if (component == m_actions)
        return;
    m_actions = component;
    relayout();
    emit actionsChanged();
}

void TitleAppBar::setExpandedHeight(qreal value)
{
    if (!m_expandedHeight.assign(value))
        return;
    relayout();
    emit expandedHeightChanged();
}

void TitleAppBar::setCollapsedHeight(qreal value)
{
    if (!m_collapsedHeight.assign(value))
        return;
    relayout();
    emit collapsedHeightChanged();
}

void TitleAppBar::setTitleHorizontalAlignment(int value)
{
    if (value == m_alignment)
        return;
    m_alignment = value;
    refresh();
    emit titleHorizontalAlignmentChanged();
}

void TitleAppBar::setWindowInsets(const QRectF &value)
{
    if (value == m_insets)
        return;
    m_insets = value;
    relayout();
    emit windowInsetsChanged();
}

void TitleAppBar::setContentPadding(const QRectF &value)
{
    if (value == m_padding)
        return;
    m_padding = value;
    relayout();
    emit contentPaddingChanged();
}

void TitleAppBar::setColors(TopAppBarColors *value)
{
    if (m_colors == value)
        return;
    if (m_colors)
        disconnect(m_colors, nullptr, this, nullptr);
    m_colors.set(this, value);
    if (value) {
        for (auto signal : {&TopAppBarColors::containerColorChanged, &TopAppBarColors::scrolledContainerColorChanged,
                            &TopAppBarColors::titleContentColorChanged, &TopAppBarColors::subtitleContentColorChanged,
                            &TopAppBarColors::navigationIconContentColorChanged, &TopAppBarColors::actionIconContentColorChanged})
            connect(value, signal, this, &TitleAppBar::refresh);
        connect(value, &QObject::destroyed, this, [this] {
            m_colors.set(this, nullptr);
            refresh();
            emit colorsChanged();
        });
    }
    refresh();
    emit colorsChanged();
}

void TitleAppBar::refresh()
{
    const auto *spec = Appearance::instance()->appBar();
    const char *heightKey = m_variant == Medium ? (m_subtitle ? "mediumWithSubtitleHeight" : "mediumHeight")
                          : m_variant == Large ? (m_subtitle ? "largeWithSubtitleHeight" : "largeHeight") : "smallHeight";
    if (m_expandedHeight.followsTheme() && m_expandedHeight.update(spec->property(heightKey).toReal()))
        emit expandedHeightChanged();
    if (flexible() && m_collapsedHeight.followsTheme() && m_collapsedHeight.update(spec->property("smallHeight").toReal()))
        emit collapsedHeightChanged();
    m_nav->setContentColor(m_colors ? m_colors->navigationIconContentColor() : spec->property("navigationIconColor").value<QColor>());
    m_tail->setContentColor(m_colors ? m_colors->actionIconContentColor() : spec->property("actionIconColor").value<QColor>());
    styleIcons(m_nav);
    styleIcons(m_tail);
    const bool centered = m_alignment == Qt::AlignHCenter;
    const auto ink = m_colors ? m_colors->titleContentColor() : spec->property("titleColor").value<QColor>();
    const auto subInk = m_colors ? m_colors->subtitleContentColor() : spec->property("subtitleColor").value<QColor>();
    auto style = [&](Labels &labels, const QByteArray &prefix) {
        labels.title->setStyle(spec->property((prefix + "Title").constData()).value<QObject *>(),
                               spec->property((prefix + "TitleLineHeight").constData()).toReal(), ink, centered);
        labels.subtitle->setStyle(spec->property((prefix + "Subtitle").constData()).value<QObject *>(),
                                  spec->property((prefix + "SubtitleLineHeight").constData()).toReal(), subInk, centered);
    };
    style(m_compact, "small");
    if (flexible())
        style(m_expanded, m_variant == Medium ? "medium" : "large");
    relayout();
}

void TitleAppBar::styleIcons(ComponentSlot *host)
{
    // Standard buttons inherit contentColor from the slot. Only standalone
    // symbols need a direct tint; never descend into a button's own content.
    if (!host->item())
        return;
    QList<QQuickItem *> pending{host->item()};
    while (!pending.isEmpty()) {
        auto *item = pending.takeLast();
        if (item->property("pressed").isValid())
            continue;
        if (!item->property("opticalSize").isValid() || !item->property("iconSize").isValid()) {
            pending.append(item->childItems());
            continue;
        }
        const auto ink = item->property("color").value<QColor>();
        if (m_tinted.value(item, Qt::black) != ink)
            continue;
        if (!m_tinted.contains(item))
            connect(item, &QObject::destroyed, this, [this, item] { m_tinted.remove(item); });
        m_tinted[item] = host->contentColor();
        item->setProperty("color", host->contentColor());
    }
}

void TitleAppBar::setBackground(const QColor &color)
{
    if (color == m_colorTarget)
        return;
    m_colorTarget = color;
    m_colorAnimation.stop();
    if (!m_ready || !m_surface->color().isValid()) {
        m_surface->setColor(color);
        return;
    }
    button::animate(m_colorAnimation, Appearance::token("appBar.motion").value<QObject *>(), m_surface->color(), color);
}

void TitleAppBar::layout()
{
    m_nav->setSource(m_navigation);
    m_tail->setSource(m_actions);
    m_compact.title->setSource(m_title);
    m_compact.subtitle->setSource(m_subtitle);
    if (flexible()) {
        m_expanded.title->setSource(m_title);
        m_expanded.subtitle->setSource(m_subtitle);
    }
    const auto *spec = Appearance::instance()->appBar();
    const qreal edge = spec->property("edge").toReal();
    const qreal inset = spec->property("titleInset").toReal();
    const qreal left = m_insets.x() + m_padding.x(), right = m_insets.width() + m_padding.width();
    const qreal top = m_insets.y() + m_padding.y(), bottom = m_insets.height() + m_padding.height();
    const qreal start = m_nav->item() ? m_nav->width() + edge : 0;
    const qreal end = m_tail->item() ? m_tail->width() + edge : 0;
    setImplicitWidth(Appearance::token("search.minWidth").toReal() + left + right + start + end);
    const qreal room = qMax<qreal>(0, width() - left - right);
    const qreal leading = qMax(inset, start + edge), trailing = qMax(inset, end + edge);
    const qreal available = qMax<qreal>(0, room - leading - trailing);
    const auto desired = qCeil(qMax(m_compact.title->implicitWidth(), m_compact.subtitle->implicitWidth()));
    const bool center = m_alignment == Qt::AlignHCenter;
    const qreal compactWidth = center ? qMin<qreal>(desired, available) : available;
    const qreal compactHeight = m_compact.measure(compactWidth);
    const qreal expanded = flexible() ? m_expanded.measure(qMax<qreal>(0, room - 2 * inset)) : 0;
    const qreal minimum = flexible() ? collapsedHeight() : 0;
    const qreal full = flexible() ? qMax(expandedHeight(), minimum + expanded) : expandedHeight();
    const qreal outer = full + top + bottom;
    const qreal limit = minimum > 0 ? qMin<qreal>(0, minimum - full) : -outer;
    if (behavior())
        behavior()->setLimit(limit);
    const qreal offset = behavior() ? qMax(limit, qMin<qreal>(0, behavior()->offset())) : 0;
    const qreal fraction = limit < 0 ? qBound<qreal>(0, offset / limit, 1) : 0;
    setImplicitHeight(outer + offset);
    setClip(offset < 0);
    m_surface->setSize(size());
    const qreal colorFraction = flexible() ? fraction : (behavior() && behavior()->scrolled() ? 1 : 0);
    setBackground(m_colors ? m_colors->containerColorFor(colorFraction) : spec->property("containerColor").value<QColor>());

    const qreal rowY = top + (minimum > 0 ? 0 : offset), rowHeight = minimum > 0 ? minimum : full;
    m_nav->setPosition({left + (mirrored() ? room - m_nav->width() - edge : edge), rowY + (rowHeight - m_nav->height()) / 2});
    m_tail->setPosition({left + (mirrored() ? edge : room - m_tail->width() - edge), rowY + (rowHeight - m_tail->height()) / 2});
    m_nav->setVisible(implicitHeight() > 0);
    m_tail->setVisible(implicitHeight() > 0);
    const qreal x = mirrored() ? trailing : leading;
    const qreal centered = qBound(x, (room - compactWidth) / 2, x + available - compactWidth);
    m_compact.column->setPosition({left + (center ? centered : x), rowY + (rowHeight - compactHeight) / 2});
    const qreal alpha = flexible() ? compactAlpha(fraction) : 1;
    m_compact.column->setOpacity(alpha);
    m_compact.column->setVisible(alpha > 0 && implicitHeight() > 0);
    m_compact.expose(alpha >= 0.5);

    // The expanded title's last baseline has a target bottom inset. When
    // vertical space runs out, sacrifice the inset, never the text itself.
    const qreal target = spec->property(m_variant == Medium ? "mediumTitleBottom" : "largeTitleBottom").toReal();
    auto *last = m_expanded.subtitle->height() > 0 ? m_expanded.subtitle : m_expanded.title;
    const qreal padding = flexible() ? qMax(0, qRound(target - last->baselineInset())) : 0;
    m_expanded.column->setPosition({left + inset, rowY + qMax(minimum, full - expanded - padding)});
    m_expanded.column->setOpacity(flexible() ? 1 - fraction : 0);
    m_expanded.column->setVisible(flexible() && fraction < 1);
    m_expanded.expose(flexible() && fraction < 0.5);
}

} // namespace md3e
