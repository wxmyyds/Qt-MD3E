#include "PlainTooltip.h"
#include <QPainter>
#include <QScopedValueRollback>

namespace md3e {
using namespace message;

TooltipBubble::TooltipBubble(bool rich, QQuickItem *parent)
    : QQuickPaintedItem(parent), m_surface(new Surface(this, rich ? QStringLiteral("richTooltipSurface") : QStringLiteral("plainTooltipSurface"))),
      m_body(new Slot(m_surface, rich ? QStringLiteral("richTooltipText") : QString())),
      m_titleSlot(rich ? new Slot(m_surface, QStringLiteral("richTooltipTitle")) : nullptr),
      m_actionSlot(rich ? new Slot(m_surface, QStringLiteral("richTooltipAction")) : nullptr),
      m_direct(new QQuickItem(m_surface)), m_rich(rich)
{
    for (auto *slot : {m_body, m_titleSlot, m_actionSlot}) {
        if (slot)
            connect(slot, &Slot::measureChanged, this, &TooltipBubble::refresh);
    }
    connect(m_direct, &QQuickItem::childrenChanged, this, &TooltipBubble::refresh);
    connect(m_direct, &QQuickItem::childrenRectChanged, this, &TooltipBubble::refresh);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &TooltipBubble::refresh);
}

void TooltipBubble::componentComplete()
{
    QQuickPaintedItem::componentComplete();
    attached(this, "Accessible.role", int(QAccessible::ToolTip));
    refresh();
}

void TooltipBubble::geometryChange(const QRectF &now, const QRectF &old)
{
    QQuickPaintedItem::geometryChange(now, old);
    if (now.size() != old.size())
        refresh();
}

void TooltipBubble::refresh()
{
    if (m_busy)
        return;
    QScopedValueRollback guard(m_busy, true);
    const QSizeF caret(metric("tooltip.caretWidth"), metric("tooltip.caretHeight"));
    const auto maximum = metric(m_rich ? "tooltip.maximumWidth" : "tooltip.plainMaximumWidth");
    const auto radius = metric(m_rich ? "tooltip.richRadius" : "tooltip.radius");
    const auto elevation = m_rich ? metric("tooltip.richElevation") : 0;
    if (!m_caretSizeSet && m_caretSize != caret) {
        m_caretSize = caret;
        emit caretSizeChanged();
    }
    if (!m_maxWidthSet && m_maxWidth != maximum) {
        m_maxWidth = maximum;
        emit maxWidthChanged();
    }
    if (!m_shapeSet && m_shape != radius) {
        m_shape = radius;
        emit shapeChanged();
    }
    if (!m_shadowElevationSet && m_shadowElevation != elevation) {
        m_shadowElevation = elevation;
        emit shadowElevationChanged();
    }
    sync();
    update();
}

void TooltipBubble::layout(QQmlComponent *content, QColor container, QColor foreground)
{
    m_surface->setFill(container, m_tonalElevation, m_shadowElevation);
    m_surface->setRadius(m_shape);
    if (!isComponentComplete())
        return;
    const qreal pad = metric(m_rich ? "tooltip.richHorizontalPadding" : "tooltip.horizontalPadding");
    const qreal top = metric(m_rich ? "tooltip.richTopPadding" : "tooltip.verticalPadding");
    const qreal bottom = m_rich ? metric(m_actionSlot->item() ? "tooltip.richBottomPadding" : "tooltip.richNoActionBottomPadding") : top;
    const qreal inner = qMax<qreal>(0, m_maxWidth - 2 * pad);
    auto *font = message::style(m_rich ? "tooltip.supportingTypography" : "tooltip.typography");
    m_body->load(content);
    m_body->setColor(foreground);
    m_body->setStyle(font);
    for (auto *slot : {m_body, m_titleSlot}) {
        if (!slot || !slot->item())
            continue;
        if (isText(slot->item()))
            slot->item()->setProperty("wrapMode", QStringLiteral("Wrap"));
        slot->constrain(inner);
    }
    const auto direct = m_direct->childItems();
    m_textStyles.removeIf([&direct](auto entry) { return !direct.contains(entry.key()); });
    for (auto *item : direct) {
        if (!isText(item))
            continue;
        if (!m_tinted.contains(item) && item->property("color").value<QColor>() == QColor(Qt::black)) {
            m_tinted.insert(item);
            connect(item, &QObject::destroyed, this, [this, item] { m_tinted.remove(item); });
        }
        if (m_tinted.contains(item))
            item->setProperty("color", foreground);
        if (font)
            m_textStyles[item].apply(item, font->font());
        item->setProperty("wrapMode", QStringLiteral("Wrap"));
        item->setWidth(qMin(item->implicitWidth(), inner));
        connect(item, &QQuickItem::implicitWidthChanged, this, &TooltipBubble::refresh, Qt::UniqueConnection);
    }
    m_direct->setSize(m_direct->childrenRect().size());
    m_direct->setVisible(!content);
    QQuickItem *body = content ? static_cast<QQuickItem *>(m_body) : m_direct;
    qreal w = 0, h = 0;
    const auto row = [&](QQuickItem *item) {
        if (h > 0)
            h += 4;
        item->setPosition({pad, top + h});
        h += item->height();
        w = qMax(w, item->width());
    };
    if (m_rich && m_titleSlot->item())
        row(m_titleSlot);
    if (content || !direct.isEmpty())
        row(body);
    if (m_rich && m_actionSlot->item()) {
        m_actionSlot->natural();
        h += h > 0 ? 8 : 4;
        row(m_actionSlot);
    }
    const auto caret = m_caretEnabled ? m_caretSize.height() : 0;
    const auto minW = metric(m_rich ? "tooltip.richMinimumWidth" : "tooltip.minimumWidth");
    const auto minH = metric(m_rich ? "tooltip.richMinimumHeight" : "tooltip.minimumHeight");
    setImplicitSize(qMin(m_maxWidth, qMax(minW, qCeil(w) + 2 * pad)), qMax(minH, qCeil(h) + top + bottom) + caret);
    m_surface->setY(m_caretAtTop ? caret : 0);
    m_surface->setSize({width(), height() - caret});
    if (!m_rich)
        body->setPosition({(width() - body->width()) / 2, (m_surface->height() - body->height()) / 2});
}

void TooltipBubble::paint(QPainter *painter)
{
    if (!m_caretEnabled)
        return;
    const qreal middle = width() / 2, half = m_caretSize.width() / 2;
    const qreal base = m_caretAtTop ? m_caretSize.height() : height() - m_caretSize.height();
    painter->setRenderHint(QPainter::Antialiasing);
    painter->setBrush(m_surface->color());
    painter->setPen(Qt::NoPen);
    painter->drawPolygon(QPolygonF{{middle - half, base}, {middle, m_caretAtTop ? 0 : height()}, {middle + half, base}});
}

PlainTooltip::PlainTooltip(QQuickItem *parent) : TooltipBubble(false, parent) { refresh(); }

void PlainTooltip::sync()
{
    if (!m_contentColorSet && m_contentColor != palette()->inverseOnSurface()) {
        m_contentColor = palette()->inverseOnSurface();
        emit contentColorChanged();
    }
    if (!m_containerColorSet && m_containerColor != palette()->inverseSurface()) {
        m_containerColor = palette()->inverseSurface();
        emit containerColorChanged();
    }
    layout(m_content, m_containerColor, m_contentColor);
}
} // namespace md3e
