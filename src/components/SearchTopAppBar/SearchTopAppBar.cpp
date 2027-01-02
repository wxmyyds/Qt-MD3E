#include "SearchTopAppBar.h"

#include "../Badge/ComponentSlot.h"
#include "../Button/ButtonStyle.h"
#include "../TooltipBox/MessageItems.h"
#include "MaterialSymbol.h"

#include <cmath>

namespace md3e {
namespace {

// Buttons read their host's contentColor themselves. A standalone symbol
// should inherit it only while the caller has not supplied a different tint.
void styleSymbols(ComponentSlot *host)
{
    QList<QQuickItem *> pending = host->childItems();
    while (!pending.isEmpty()) {
        auto *child = pending.takeLast();
        if (child->property("pressed").isValid())
            continue;
        auto *symbol = qobject_cast<MaterialSymbol *>(child);
        if (!symbol) {
            pending.append(child->childItems());
            continue;
        }
        if (symbol->color() != Qt::black)
            continue;
        symbol->setColor(host->contentColor());
        QObject::connect(host, &ComponentSlot::contentColorChanged, symbol, [host, symbol, tint = host->contentColor()]() mutable {
            if (symbol->color() == tint) {
                tint = host->contentColor();
                symbol->setColor(tint);
            }
        });
    }
}

} // namespace

SearchTopAppBar::SearchTopAppBar(QQuickItem *parent)
    : BarItem(parent), m_surface(new message::Surface(this, QStringLiteral("appBarSurface"))),
      m_nav(new ComponentSlot(this)), m_middle(new QQuickItem(this)), m_entry(new SearchBar(m_middle)),
      m_tail(new ComponentSlot(this))
{
    m_width.update(int(SearchBarWidth::Bounded));
    connect(this, &SearchTopAppBar::searchBarWidthChanged, this, &SearchTopAppBar::relayout);
    m_entry->setObjectName(QStringLiteral("appBarSearch"));
    connect(m_entry, &SearchHost::searchStateChanged, this, &SearchTopAppBar::searchStateChanged);
    connect(m_entry, &SearchBar::shapeChanged, this, &SearchTopAppBar::shapeChanged);
    connect(m_entry, &QQuickItem::heightChanged, this, &SearchTopAppBar::relayout);
    for (auto *host : {m_nav, m_tail}) {
        connect(host, &ComponentSlot::itemChanged, this, [this, host] {
            styleSymbols(host);
            relayout();
        });
        connect(host, &QQuickItem::widthChanged, this, &SearchTopAppBar::relayout);
        connect(host, &QQuickItem::heightChanged, this, &SearchTopAppBar::relayout);
    }
    connect(&m_colorAnimation, &QVariantAnimation::valueChanged, this, [this](const QVariant &value) {
        m_background = value.value<QColor>();
        paintBackground();
    });
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SearchTopAppBar::relayout);
    setColors(new SearchTopAppBarColors(this));
}

SearchTopAppBar::~SearchTopAppBar()
{
    for (auto *host : {m_nav, m_tail})
        disconnect(host, nullptr, this, nullptr);
    disconnect(m_entry, nullptr, this, nullptr);
}

void SearchTopAppBar::classBegin()
{
    BarItem::classBegin();
    m_ready = false;
}

void SearchTopAppBar::componentComplete()
{
    BarItem::componentComplete();
    m_ready = true;
}

void SearchTopAppBar::setInputField(QQmlComponent *value)
{
    if (m_input == value)
        return;
    m_input = value;
    relayout();
    emit inputFieldChanged();
}

void SearchTopAppBar::setNavigationIcon(QQmlComponent *value)
{
    if (m_navigation == value)
        return;
    m_navigation = value;
    relayout();
    emit navigationIconChanged();
}

void SearchTopAppBar::setActions(QQmlComponent *value)
{
    if (m_actions == value)
        return;
    m_actions = value;
    relayout();
    emit actionsChanged();
}

void SearchTopAppBar::setSearchBarHorizontalAlignment(int value)
{
    if (m_alignment == value)
        return;
    m_alignment = value;
    relayout();
    emit searchBarHorizontalAlignmentChanged();
}

void SearchTopAppBar::setSearchBarWidth(const QVariant &value)
{
    if (m_width.assign(this, button::value(value), &SearchTopAppBar::searchBarWidthChanged))
        emit searchBarWidthChanged();
}

void SearchTopAppBar::setTonalElevation(qreal value)
{
    if (m_tone == value)
        return;
    m_tone = value;
    updateColors();
    emit tonalElevationChanged();
}

void SearchTopAppBar::setShadowElevation(qreal value)
{
    if (m_shadow == value)
        return;
    m_shadow = value;
    updateColors();
    emit shadowElevationChanged();
}

void SearchTopAppBar::setContentPadding(const QRectF &value)
{
    if (m_padding == value)
        return;
    m_padding = value;
    relayout();
    emit contentPaddingChanged();
}

void SearchTopAppBar::setWindowInsets(const QRectF &value)
{
    if (m_insets == value)
        return;
    m_insets = value;
    relayout();
    emit windowInsetsChanged();
}

void SearchTopAppBar::setColors(SearchTopAppBarColors *value)
{
    if (m_colors == value)
        return;
    if (m_colors)
        disconnect(m_colors, nullptr, this, nullptr);
    m_colors.set(this, value);
    if (value) {
        for (auto signal : {&SearchTopAppBarColors::appBarContainerColorChanged, &SearchTopAppBarColors::scrolledAppBarContainerColorChanged,
                            &SearchTopAppBarColors::scrolledSearchBarContainerColorChanged, &SearchTopAppBarColors::appBarNavigationIconColorChanged,
                            &SearchTopAppBarColors::appBarActionIconColorChanged})
            connect(value, signal, this, &SearchTopAppBar::updateColors);
        connect(value, &SearchTopAppBarColors::searchBarColorsChanged, this, &SearchTopAppBar::bindSearchColors);
        connect(value, &QObject::destroyed, this, [this] {
            bindSearchColors();
            emit colorsChanged();
        });
    }
    bindSearchColors();
    relayout();
    emit colorsChanged();
}

void SearchTopAppBar::bindSearchColors()
{
    if (m_searchColors)
        disconnect(m_searchColors, nullptr, this, nullptr);
    auto *nested = m_colors ? m_colors->searchBarColors() : nullptr;
    m_searchColors.set(this, nested);
    if (nested) {
        connect(nested, &SearchBarColors::containerColorChanged, this, &SearchTopAppBar::updateColors);
        connect(nested, &QObject::destroyed, this, &SearchTopAppBar::updateColors);
    }
    updateColors();
}

void SearchTopAppBar::paintBackground()
{
    m_surface->setFill(m_background, m_transparent ? 0 : m_tone, m_transparent ? 0 : m_shadow);
}

void SearchTopAppBar::updateColors()
{
    const bool scrolled = behavior() && behavior()->scrolled();
    m_nav->setContentColor(m_colors ? m_colors->appBarNavigationIconColor() : message::ink("appBar.navigationIconColor"));
    m_tail->setContentColor(m_colors ? m_colors->appBarActionIconColor() : message::ink("appBar.actionIconColor"));
    const auto base = m_colors ? m_colors->appBarContainerColor() : message::ink("appBar.containerColor");
    m_transparent = base.alpha() == 0;
    const auto target = !scrolled ? base : m_colors ? m_colors->scrolledAppBarContainerColor() : message::ink("appBar.scrolledContainerColor");
    if (target != m_target) {
        m_target = target;
        m_colorAnimation.stop();
        if (!m_ready || !m_background.isValid())
            m_background = target;
        else
            button::animate(m_colorAnimation, message::object("appBar.motion"), m_background, target);
    }
    paintBackground();
    const auto entryColor = m_searchColors ? m_searchColors->containerColor() : message::ink("appBar.searchContainerColor");
    const auto scrolledColor = m_colors ? m_colors->scrolledSearchBarContainerColor() : message::ink("appBar.scrolledSearchContainerColor");
    m_entry->colors()->setContainerColor(scrolled ? scrolledColor : entryColor);
    m_entry->setTonalElevation(m_transparent ? m_tone : 0);
    m_entry->setShadowElevation(m_transparent ? m_shadow : 0);
}

void SearchTopAppBar::layout()
{
    m_nav->setSource(m_navigation);
    m_entry->setInputField(m_input);
    m_tail->setSource(m_actions);
    const qreal edge = message::metric("appBar.edge"), gap = message::metric("appBar.searchGap");
    const qreal row = message::metric("appBar.smallHeight");
    const qreal left = m_insets.x() + m_padding.x(), right = m_insets.width() + m_padding.width();
    const qreal top = m_insets.y() + m_padding.y(), bottom = m_insets.height() + m_padding.height();
    const qreal start = m_nav->item() ? m_nav->width() + edge : 0;
    const qreal end = m_tail->item() ? m_tail->width() + edge : 0;
    const qreal outer = top + row + bottom;
    if (behavior())
        behavior()->setLimit(-outer);
    const qreal offset = behavior() ? qMax(-outer, qMin(0., behavior()->offset())) : 0;
    setImplicitSize(message::metric("search.minWidth") + left + right + start + end, outer + offset);
    setClip(offset < 0);
    m_surface->setSize(size());
    updateColors();

    const qreal room = qMax(0., width() - left - right), y = top + offset;
    m_nav->setPosition({left + (mirrored() ? room - m_nav->width() - edge : edge), y + (row - m_nav->height()) / 2});
    m_tail->setPosition({left + (mirrored() ? edge : room - m_tail->width() - edge), y + (row - m_tail->height()) / 2});
    m_middle->setPosition({left + (mirrored() ? end : start), y});
    m_middle->setSize({qMax(0., room - start - end), row});
    m_nav->setVisible(implicitHeight() > 0);
    m_middle->setVisible(implicitHeight() > 0);
    m_tail->setVisible(implicitHeight() > 0);

    const qreal available = qMax(0., m_middle->width() - 2 * gap);
    const auto adaptive = message::field(searchBarWidth(), "maxWidth");
    const qreal maximum = adaptive.isValid() ? adaptive.toReal() : message::metric("search.maxWidth");
    const qreal preferred = adaptive.isValid() ? qMax(message::metric("appBar.searchBreakpoint"),
                                                      std::round(available * message::metric("appBar.searchWidthFraction"))) : maximum;
    const qreal span = qMin(available, adaptive.isValid() ? qMin(std::round(maximum), preferred) : preferred);
    const bool fromLeft = (m_alignment == Qt::AlignLeft) != mirrored();
    const qreal remaining = m_middle->width() - span;
    const qreal x = m_alignment == Qt::AlignHCenter ? remaining / 2 : fromLeft ? gap : remaining - gap;
    m_entry->setMaximumWidth(maximum);
    m_entry->setWidth(span);
    m_entry->setPosition({x, (row - m_entry->height()) / 2});
}

} // namespace md3e
