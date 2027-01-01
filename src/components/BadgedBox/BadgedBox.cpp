#include "BadgedBox.h"
#include "../Badge/ComponentSlot.h"

#include <QQmlContext>
#include <QQmlProperty>

namespace md3e {

BadgedBox::BadgedBox(QQuickItem *parent)
    : QQuickItem(parent), m_anchor(new QQuickItem(this)), m_badgeHost(new ComponentSlot(this))
{
    m_badgeHost->setObjectName(QStringLiteral("badgedBoxBadge"));
    connect(m_anchor, &QQuickItem::childrenRectChanged, this, &BadgedBox::measure);
    connect(m_badgeHost, &QQuickItem::widthChanged, this, &BadgedBox::layout);
    connect(m_badgeHost, &QQuickItem::heightChanged, this, &BadgedBox::layout);
    measure();
}

void BadgedBox::setBadge(QQmlComponent *badge)
{
    if (m_badge == badge)
        return;
    if (m_badge)
        disconnect(m_badge, nullptr, this, nullptr);
    m_badge = badge;
    if (badge)
        connect(badge, &QObject::destroyed, this, &BadgedBox::badgeChanged);
    if (isComponentComplete())
        m_badgeHost->setSource(badge);
    emit badgeChanged();
}

QQmlListProperty<QObject> BadgedBox::content()
{
    return m_anchor->property("data").value<QQmlListProperty<QObject>>();
}

void BadgedBox::componentComplete()
{
    QQuickItem::componentComplete();
    if (auto *context = qmlContext(this); context && context->isValid()) {
        QQmlProperty::write(this, QStringLiteral("LayoutMirroring.childrenInherit"), true, context);
        QQmlProperty(this, QStringLiteral("LayoutMirroring.enabled"), context).connectNotifySignal(this, SLOT(layout()));
    }
    m_badgeHost->setSource(m_badge);
    measure();
}

void BadgedBox::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size())
        layout();
}

void BadgedBox::measure()
{
    const auto bounds = m_anchor->childrenRect();
    setImplicitSize(bounds.width(), bounds.height());
    layout();
}

void BadgedBox::layout()
{
    // Geometry can still change while the visual tree outlives its QML engine.
    auto *context = qmlContext(this);
    if (context && !context->isValid())
        return;
    const bool rtl = context && QQmlProperty::read(this, QStringLiteral("LayoutMirroring.enabled"), context).toBool();
    m_anchor->setSize(size());
    const qreal w = m_badgeHost->width(), h = m_badgeHost->height();
    const bool dot = h <= 8 && w <= 8;
    const qreal inset = dot ? 6 : 12;
    m_badgeHost->setPosition({rtl ? inset - w : width() - inset, dot ? 0 : (h > 14 ? -h / 2 : 14 - h)});
}

} // namespace md3e
