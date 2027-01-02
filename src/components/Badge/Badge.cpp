#include "Badge.h"
#include "BarSurface.h"
#include "ComponentSlot.h"
#include "Appearance.h"

#include <QQmlContext>
#include <QQmlProperty>

namespace md3e {

Badge::Badge(QQuickItem *parent)
    : QQuickItem(parent), m_surface(new BarSurface(this)), m_slot(new ComponentSlot(m_surface)),
      m_inner(new QQuickItem(m_surface))
{
    m_surface->setObjectName(QStringLiteral("badgeSurface"));
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &Badge::refresh);
    connect(m_slot, &ComponentSlot::itemChanged, this, &Badge::styleChildren);
    connect(m_slot, &QQuickItem::implicitWidthChanged, this, &Badge::measure);
    connect(m_slot, &QQuickItem::implicitHeightChanged, this, &Badge::layout);
    connect(m_inner, &QQuickItem::childrenRectChanged, this, &Badge::measure);
    connect(m_inner, &QQuickItem::childrenChanged, this, &Badge::styleChildren);
    refresh();
}

void Badge::setContainerColor(const QColor &color)
{
    m_customContainer = true;
    if (m_container == color)
        return;
    m_container = color;
    refresh();
    emit containerColorChanged();
}

void Badge::setContentColor(const QColor &color)
{
    m_customInk = true;
    if (m_ink == color)
        return;
    m_ink = color;
    refresh();
    emit contentColorChanged();
}

void Badge::setContent(QQmlComponent *content)
{
    if (m_content == content)
        return;
    if (m_content)
        disconnect(m_content, nullptr, this, nullptr);
    m_content = content;
    if (content)
        connect(content, &QObject::destroyed, this, [this] { m_content.clear(); measure(); emit contentChanged(); });
    if (isComponentComplete())
        m_slot->setSource(content);
    measure();
    emit contentChanged();
}

QQmlListProperty<QObject> Badge::contentData()
{
    return m_inner->property("data").value<QQmlListProperty<QObject>>();
}

void Badge::componentComplete()
{
    QQuickItem::componentComplete();
    QQmlProperty::write(this, QStringLiteral("Accessible.ignored"), true, qmlContext(this));
    m_slot->setSource(m_content);
    styleChildren();
}

void Badge::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size())
        layout();
}

void Badge::refresh()
{
    if (!m_customContainer) {
        const auto color = Appearance::token("badge.containerColor").value<QColor>();
        if (m_container != color) {
            m_container = color;
            emit containerColorChanged();
        }
    }
    if (!m_customInk) {
        const auto ink = Appearance::instance()->contentColorFor(m_container);
        if (m_ink != ink) {
            m_ink = ink;
            emit contentColorChanged();
        }
    }
    m_surface->setColor(m_container);
    m_slot->setContentColor(m_ink);
    styleChildren();
}

void Badge::measure()
{
    const bool occupied = m_content || !m_inner->childItems().isEmpty();
    if (m_hasSlot != occupied) {
        m_hasSlot = occupied;
        emit hasSlotChanged();
    }
    const auto inner = m_inner->childrenRect().size();
    m_inner->setSize(inner);
    const qreal w = m_content ? m_slot->implicitWidth() : inner.width();
    const qreal h = Appearance::token(occupied ? "badge.height" : "badge.dotSize").toReal();
    const qreal padding = Appearance::token("badge.horizontalPadding").toReal();
    setImplicitSize(occupied ? qMax<qreal>(h, qCeil(w) + 2 * padding) : h, h);
    layout();
}

void Badge::layout()
{
    m_surface->setSize(size());
    m_surface->setRadius(height() / 2);
    for (auto *host : {static_cast<QQuickItem *>(m_slot), m_inner})
        host->setPosition({(width() - host->width()) / 2, (height() - host->height()) / 2});
}

void Badge::styleChildren()
{
    auto children = m_inner->childItems();
    if (m_slot->item())
        children.append(m_slot->item());
    const auto detached = [&children](auto entry) { return !children.contains(entry.key()); };
    m_tinted.removeIf(detached);
    m_textStyles.removeIf(detached);
    if (isComponentComplete()) {
        for (auto *item : children) {
            if (!item->property("lineHeightMode").isValid() || !item->property("text").isValid())
                continue;
            const auto ink = item->property("color").value<QColor>();
            const bool tint = m_tinted.contains(item) ? m_tinted.value(item) == ink : ink == Qt::black;
            if (tint) {
                m_tinted[item] = m_ink;
                if (ink != m_ink)
                    item->setProperty("color", m_ink);
            } else {
                m_tinted.remove(item);
            }
            QFont font;
            font.setFamily(Appearance::token("badge.typography.family").toString());
            font.setPixelSize(qRound(Appearance::token("badge.typography.pixelSize").toReal()));
            font.setWeight(static_cast<QFont::Weight>(Appearance::token("badge.typography.weight").toInt()));
            font.setLetterSpacing(QFont::AbsoluteSpacing, Appearance::token("badge.typography.letterSpacing").toReal());
            m_textStyles[item].apply(item, font);
            item->setProperty("horizontalAlignment", int(Qt::AlignHCenter));
            item->setProperty("verticalAlignment", int(Qt::AlignVCenter));
            if (auto *context = qmlContext(item); context && context->isValid())
                QQmlProperty::write(item, QStringLiteral("Accessible.ignored"), true, context);
        }
    }
    measure();
}

} // namespace md3e
