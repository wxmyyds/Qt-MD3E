#include "ShortNavigationBar.h"
#include "../ShortNavigationBarArrangement/ShortNavigationBarArrangement.h"
#include <QKeyEvent>
#include <QScopedValueRollback>

namespace md3e {
using namespace message;

bool message::moveFocus(QQuickItem *host, const char *marker, bool forward)
{
    QList<QQuickItem *> destinations;
    int current = -1;
    const auto children = host->childItems();
    for (auto *item : children) {
        if (!item->isVisible() || !item->isEnabled() || !item->property(marker).toBool())
            continue;
        if (item->hasActiveFocus())
            current = destinations.size();
        destinations << item;
    }
    const int count = destinations.size();
    if (current < 0 || count < 2)
        return false;
    auto *next = destinations[(current + (forward ? 1 : -1) + count) % count];
    next->forceActiveFocus(forward ? Qt::TabFocusReason : Qt::BacktabFocusReason);
    return true;
}

ShortNavigationBar::ShortNavigationBar(QQuickItem *parent)
    : QQuickItem(parent), m_surface(new Surface(this, QStringLiteral("shortNavBarSurface"))),
      m_host(new QQuickItem(this)), m_direction(new Direction(this))
{
    connect(m_host, &QQuickItem::childrenChanged, this, &ShortNavigationBar::watch);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ShortNavigationBar::refresh);
    connect(m_direction, &Direction::changed, this, &ShortNavigationBar::refresh);
    refresh();
}

ShortNavigationBar::~ShortNavigationBar()
{
    // QQuickItem tears down the visual tree in its base destructor and can
    // emit visibleChanged while this derived object is no longer alive.
    // Disconnect child notifications before that phase instead of letting a
    // lambda call back into a destructed ShortNavigationBar.
    disconnect(m_host, nullptr, this, nullptr);
    for (const auto &item : std::as_const(m_items)) {
        if (item)
            disconnect(item, nullptr, this, nullptr);
    }
    disconnect(m_direction, nullptr, this, nullptr);
    disconnect(Appearance::instance(), nullptr, this, nullptr);
}

void ShortNavigationBar::componentComplete()
{
    QQuickItem::componentComplete();
    m_direction->bind();
    attached(this, "LayoutMirroring.childrenInherit", true);
    attached(this, "Layout.fillWidth", true);
    attached(this, "Accessible.role", int(QAccessible::ToolBar));
    watch();
}

QVariantList ShortNavigationBar::items() const
{
    QVariantList list;
    for (const auto &item : m_items) {
        if (item && item->isVisible() && item->property("_isShortNavItem").toBool())
            list << QVariant::fromValue(item.data());
    }
    return list;
}

void ShortNavigationBar::watch()
{
    for (const auto &item : std::as_const(m_items)) {
        if (item)
            disconnect(item, nullptr, this, nullptr);
    }
    m_items.clear();
    const auto children = m_host->childItems();
    for (auto *item : children) {
        m_items << item;
        connect(item, &QQuickItem::visibleChanged, this, [this] { refresh(); emit itemsChanged(); });
        connect(item, &QQuickItem::implicitWidthChanged, this, &ShortNavigationBar::refresh);
    }
    refresh();
    emit itemsChanged();
}

void ShortNavigationBar::refresh()
{
    if (m_busy)
        return;
    QScopedValueRollback guard(m_busy, true);
    if (!m_containerColorSet && m_containerColor != ink("navigationBar.containerColor")) {
        m_containerColor = ink("navigationBar.containerColor");
        emit containerColorChanged();
    }
    if (!m_contentColorSet && m_contentColor != palette()->onSurfaceVariant()) {
        m_contentColor = palette()->onSurfaceVariant();
        emit contentColorChanged();
    }
    const auto list = items();
    const int n = list.size();
    qreal natural = 0;
    for (const auto &item : list)
        natural += item.value<QQuickItem *>()->implicitWidth();
    const qreal minHeight = metric("navigationBar.containerHeight");
    setImplicitSize(qMax<qreal>(320, natural), minHeight + m_windowInsets.y() + m_windowInsets.height());
    attached(this, "Layout.minimumHeight", implicitHeight());
    m_surface->setFill(m_containerColor);
    m_surface->setSize(size());
    m_host->setSize(size());
    if (!n)
        return;
    const qreal inner = qMax<qreal>(0, width() - m_windowInsets.x() - m_windowInsets.width());
    const qreal h = qMax(minHeight, height() - m_windowInsets.y() - m_windowInsets.height());
    const qreal side = m_arrangement == ShortNavigationBarArrangement::Centered ? inner * qMax(0, 70 - 10 * n) / 200 : 0;
    const qreal w = (inner - 2 * side) / n;
    for (int i = 0; i < n; ++i) {
        auto *item = list[i].value<QQuickItem *>();
        item->setPosition({m_windowInsets.x() + side + (m_direction->rtl() ? n - i - 1 : i) * w, m_windowInsets.y()});
        item->setSize({w, h});
    }
}

void ShortNavigationBar::geometryChange(const QRectF &now, const QRectF &old)
{
    QQuickItem::geometryChange(now, old);
    if (now.size() != old.size())
        refresh();
}

void ShortNavigationBar::keyPressEvent(QKeyEvent *event)
{
    if ((event->key() == Qt::Key_Left || event->key() == Qt::Key_Right)
        && moveFocus(m_host, "_isShortNavItem", (event->key() == Qt::Key_Right) != m_direction->rtl())) {
        event->accept();
        return;
    }
    QQuickItem::keyPressEvent(event);
}
} // namespace md3e
