#include "FlexibleBottomAppBar.h"
#include "ToolbarItems.h"
#include "../Badge/BarSurface.h"
#include "../Button/ButtonStyle.h"
#include "Appearance.h"

namespace md3e {

FlexibleBottomAppBar::FlexibleBottomAppBar(QQuickItem *parent)
    : ToolbarNavigation(parent), m_surface(new BarSurface(this)), m_items(new ToolbarItems(this))
{
    m_arrangement.update(QStringLiteral("spaceBetween"));
    connect(this, &FlexibleBottomAppBar::contentPaddingChanged, this, &FlexibleBottomAppBar::relayout);
    connect(this, &FlexibleBottomAppBar::horizontalArrangementChanged, this, &FlexibleBottomAppBar::relayout);
    setTargets({m_items}, nullptr);
    setDragAxis(false, false);
    connect(m_items, &QQuickItem::implicitWidthChanged, this, &FlexibleBottomAppBar::relayout);
    connect(m_items, &QQuickItem::implicitHeightChanged, this, &FlexibleBottomAppBar::relayout);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &FlexibleBottomAppBar::refresh);
    refresh();
}

QQmlListProperty<QObject> FlexibleBottomAppBar::content() { return m_items->content(); }

void FlexibleBottomAppBar::refresh()
{
    if (!m_customBackground) {
        auto color = Appearance::token("toolbar.standardContainerColor").value<QColor>();
        if (m_background != color) {
            m_background = color;
            emit containerColorChanged();
        }
    }
    if (!m_customInk) {
        auto ink = Appearance::instance()->contentColorFor(m_background);
        if (m_ink != ink) {
            m_ink = ink;
            emit contentColorChanged();
        }
    }
    if (m_padding.followsTheme()) {
        const auto padding = ToolbarItems::padding(Appearance::token("toolbar.dockedPadding").toReal(), 0);
        if (m_padding.update(padding))
            emit contentPaddingChanged();
    }
    if (!m_customHeight) {
        const auto h = Appearance::token("toolbar.containerSize").toReal();
        if (m_height != h) {
            m_height = h;
            emit expandedHeightChanged();
        }
    }
    m_surface->setColor(m_background);
    m_items->setPalette(m_ink, m_background == Appearance::token("toolbar.vibrantContainerColor").value<QColor>());
    relayout();
}

void FlexibleBottomAppBar::setContainerColor(const QColor &color)
{
    m_customBackground = true;
    if (color == m_background)
        return;
    m_background = color;
    refresh();
    emit containerColorChanged();
}

void FlexibleBottomAppBar::setContentColor(const QColor &color)
{
    m_customInk = true;
    if (color == m_ink)
        return;
    m_ink = color;
    refresh();
    emit contentColorChanged();
}

void FlexibleBottomAppBar::setContentPadding(const QVariant &value)
{
    if (m_padding.assign(this, button::value(value), &FlexibleBottomAppBar::contentPaddingChanged))
        emit contentPaddingChanged();
}

void FlexibleBottomAppBar::setHorizontalArrangement(const QVariant &value)
{
    if (m_arrangement.assign(this, button::value(value), &FlexibleBottomAppBar::horizontalArrangementChanged))
        emit horizontalArrangementChanged();
}

void FlexibleBottomAppBar::setExpandedHeight(qreal value)
{
    m_customHeight = true;
    if (m_height == value)
        return;
    m_height = value;
    relayout();
    emit expandedHeightChanged();
}

void FlexibleBottomAppBar::setWindowInsets(const QRectF &value)
{
    if (m_insets == value)
        return;
    m_insets = value;
    relayout();
    emit windowInsetsChanged();
}

void FlexibleBottomAppBar::layout()
{
    auto arrangement = horizontalArrangement();
    // ToolbarItems caches its input across layout passes. Only pass value data.
    if (auto *object = arrangement.value<QObject *>())
        arrangement = QVariantMap{{QStringLiteral("spacing"), object->property("spacing").toReal()},
                                  {QStringLiteral("alignment"), object->property("alignment").toString()}};
    m_items->arrange(mirrored(), arrangement);
    const auto padding = button::padding(contentPadding());
    const qreal start = padding.left(), end = padding.right();
    const qreal top = padding.top(), bottom = padding.bottom();
    const qreal horizontal = m_insets.x() + m_insets.width() + start + end;
    const qreal body = qIsFinite(m_height) && m_height > 0 ? m_height : Appearance::token("toolbar.containerSize").toReal();
    const qreal inner = qMax(body - top - bottom, m_items->implicitHeight());
    const qreal full = inner + top + bottom + m_insets.y() + m_insets.height();
    if (behavior())
        behavior()->setLimit(-full);
    const qreal offset = behavior() ? behavior()->offset() : 0;
    setImplicitSize(m_items->implicitWidth() + horizontal, qMax<qreal>(0, full + offset));
    setClip(offset < 0);
    m_surface->setSize(size());
    m_items->setPosition({m_insets.x() + (mirrored() ? end : start), m_insets.y() + top});
    m_items->setSize({qMax<qreal>(0, width() - horizontal), inner});
    // The bottom inset can scroll off before any action is clipped.
    expose(m_items, isEnabled() && isVisible() && height() >= m_items->y() + (inner + m_items->implicitHeight()) / 2);
}

} // namespace md3e
