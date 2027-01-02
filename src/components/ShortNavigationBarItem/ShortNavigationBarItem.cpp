#include "ShortNavigationBarItem.h"
#include "../Button/ButtonStyle.h"
#include "../NavigationItemIconPosition/NavigationItemIconPosition.h"

namespace md3e {
using namespace message;

NavigationItemBase::NavigationItemBase(bool rail, QQuickItem *parent)
    : ActionItem(false, parent), m_rail(rail), m_pill(new Surface(m_surface, QStringLiteral("navIndicator"))),
      m_iconSlot(new Slot(this, QStringLiteral("navIcon"))), m_labelSlot(new Slot(this, QStringLiteral("navLabel"))),
      m_colors(this, new NavigationItemColors(this))
{
    observe(m_colors, this, "refresh()");
    connect(m_iconSlot, &Slot::measureChanged, this, &NavigationItemBase::refresh);
    connect(m_labelSlot, &Slot::measureChanged, this, &NavigationItemBase::refresh);
    connect(&m_motion, &QVariantAnimation::valueChanged, this, [this](const QVariant &value) {
        m_progress = qBound<qreal>(0, value.toReal(), 1);
        updatePill();
    });
}

ShortNavigationBarItem::ShortNavigationBarItem(QQuickItem *parent) : NavigationItemBase(false, parent) { refresh(); }

void NavigationItemBase::setColors(NavigationItemColors *colors)
{
    if (m_colors == colors)
        return;
    if (m_colors)
        disconnect(m_colors, nullptr, this, nullptr);
    m_colors.set(this, colors);
    observe(colors, this, "refresh()");
    refresh();
    emit colorsChanged();
}

void NavigationItemBase::activate()
{
    button::invoke(this, m_onClick);
}

void NavigationItemBase::updatePill()
{
    const auto w = m_surface->width() * (.4 + .6 * m_progress);
    m_pill->setSize({w, m_surface->height()});
    m_pill->setX((m_surface->width() - w) / 2);
    m_pill->setRadius(m_surface->height() / 2);
    m_pill->setOpacity(m_selected || m_progress > .01 ? qMin<qreal>(1, m_progress * 1.4) : 0);
}

void NavigationItemBase::layout(bool expanded, const QVariant &padding)
{
    if (!m_colors)
        return;
    const int position = expanded ? NavigationItemIconPosition::Start : NavigationItemIconPosition::Top;
    if (!m_iconPositionSet && m_iconPosition != position) {
        m_iconPosition = position;
        emit iconPositionChanged();
    }
    const bool rtl = m_direction->rtl();
    const bool start = m_iconPosition == NavigationItemIconPosition::Start;
    const bool horizontalRail = m_rail && expanded && start;
    const auto *spec = m_rail ? Appearance::instance()->navigationRail() : Appearance::instance()->navigationBar();
    const auto token = [spec](const char *key) { return spec->property(key).toReal(); };
    const qreal iconSize = token("iconSize");
    const auto iconInk = m_colors->resolveIcon(isEnabled(), m_selected);
    const auto textInk = m_colors->resolveText(isEnabled(), m_selected, start);
    const bool changed = iconInk != iconColor() || textInk != textColor();
    m_iconSlot->load(m_icon);
    m_labelSlot->load(m_label);
    m_iconSlot->setColor(iconInk);
    m_labelSlot->setColor(textInk);
    m_labelSlot->setStyle(qobject_cast<TypeStyle *>(spec->property(horizontalRail ? "expandedTypography" : "typography").value<QObject *>()));
    if (auto *item = m_iconSlot->item()) {
        if (item->property("iconSize").toReal() == 22)
            item->setProperty("iconSize", iconSize);
        attached(item, "Accessible.ignored", true, this);
    }
    if (auto *item = m_labelSlot->item(); isText(item)) {
        item->setProperty("elide", int(Qt::ElideRight));
        item->setProperty("maximumLineCount", 1);
        attached(item, "Accessible.ignored", true, this);
    }
    m_iconSlot->natural();
    if (changed)
        emit colorsResolved();
    describe(QAccessible::PageTab, m_selected, m_labelSlot->label());
    m_surface->setStateLayerColor(m_selected ? m_colors->selectedIconColor() : palette()->onSurface());
    m_surface->setRippleColor(m_colors->selectedIconColor());
    m_pill->setFill(m_colors->selectedIndicatorColor());
    const auto horizontal = field(padding, "horizontal"), vertical = field(padding, "vertical");
    const qreal pad = horizontal.isValid() ? horizontal.toReal() : token("horizontalLeadingSpace");
    const qreal topGap = token("verticalIconLabelSpace"), gap = m_rail ? 12 : token("horizontalIconLabelSpace");
    const qreal edge = horizontalRail ? token("edgeInset") : 0;
    const qreal preferred = start ? 2 * pad + iconSize + (m_label ? gap + m_labelSlot->implicitWidth() : 0) : token("verticalIndicatorWidth");
    const qreal h = !start ? token("verticalIndicatorHeight") : m_rail ? qMax(token("horizontalIndicatorHeight"),
        iconSize + 2 * (vertical.isValid() ? vertical.toReal() : 16)) : token("horizontalIndicatorHeight");
    const qreal natural = start ? preferred : qMax(preferred, m_labelSlot->implicitWidth());
    setImplicitSize(m_rail ? (horizontalRail ? qMax(token("minimumWidth"), preferred + 2 * edge) : token("collapsedWidth"))
                            : natural + 2 * token("verticalHorizontalPadding"), horizontalRail ? h : token("containerHeight"));
    const qreal w = qMax<qreal>(0, qMin(width() - 2 * edge, preferred));
    m_labelSlot->constrain(start ? w - 2 * pad - iconSize - gap : width() - 8);
    const qreal x = horizontalRail ? (rtl ? width() - edge - w : edge) : (width() - w) / 2;
    const qreal y = (height() - h - (!start && m_label ? topGap + m_labelSlot->height() : 0)) / 2;
    m_input->setSize(size());
    m_input->setBackgroundInsets({x, y, width() - x - w, height() - y - h});
    m_surface->setTargetShape(h / 2);
    m_iconSlot->setPosition({x + (start ? (rtl ? w - pad - m_iconSlot->width() : pad) : (w - m_iconSlot->width()) / 2),
                             y + (h - m_iconSlot->height()) / 2});
    const qreal textX = rtl ? m_iconSlot->x() - gap - m_labelSlot->width() : m_iconSlot->x() + m_iconSlot->width() + gap;
    m_labelSlot->setPosition({start ? textX : (width() - m_labelSlot->width()) / 2,
                              start ? y + (h - m_labelSlot->height()) / 2 : y + h + topGap});
    if (!m_initialized || !isEnabled() || !isVisible()) {
        m_motion.stop();
        m_progress = m_selected ? 1 : 0;
    } else if (m_target != m_selected) {
        motion(m_motion, m_rail ? "navigationRail.indicatorMotion" : "navigationBar.indicatorMotion", m_progress, m_selected ? 1. : 0.);
        m_motion.start();
    }
    m_target = m_selected;
    updatePill();
}
} // namespace md3e
