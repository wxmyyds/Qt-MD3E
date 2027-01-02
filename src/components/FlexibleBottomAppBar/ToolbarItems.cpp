#include "ToolbarItems.h"
#include "Appearance.h"

#include <QQmlContext>
#include <QQmlProperty>
#include <QScopedValueRollback>

namespace md3e {

ToolbarItems::ToolbarItems(QQuickItem *parent, bool vertical) : QQuickItem(parent), m_vertical(vertical)
{
    setObjectName(QStringLiteral("toolbarContent"));
    connect(this, &QQuickItem::childrenChanged, this, [this] {
        synchronize();
        polish(); // A Repeater may still stackBefore() after childrenChanged.
    });
    connect(this, &QQuickItem::visibleChanged, this, &ToolbarItems::measure);
}

QQmlListProperty<QObject> ToolbarItems::content()
{
    return property("data").value<QQmlListProperty<QObject>>();
}

QVariantMap ToolbarItems::padding(qreal horizontal, qreal vertical)
{
    return {{QStringLiteral("start"), horizontal}, {QStringLiteral("end"), horizontal},
            {QStringLiteral("top"), vertical}, {QStringLiteral("bottom"), vertical}};
}

void ToolbarItems::setPalette(const QColor &ink, bool vibrant)
{
    if (m_ink != ink) {
        m_ink = ink;
        emit contentColorChanged();
    }
    const auto background = Appearance::token(vibrant ? "toolbar.vibrantSelectedContainerColor"
                                                      : "toolbar.standardSelectedContainerColor").value<QColor>();
    const auto foreground = Appearance::token(vibrant ? "toolbar.vibrantSelectedContentColor"
                                                      : "toolbar.standardSelectedContentColor").value<QColor>();
    if (m_selected != background) {
        m_selected = background;
        emit selectedContainerColorChanged();
    }
    if (m_selectedInk != foreground) {
        m_selectedInk = foreground;
        emit selectedContentColorChanged();
    }
}

void ToolbarItems::arrange(bool rtl, const QVariant &arrangement)
{
    const auto spacing = arrangement.isValid() ? arrangement.toMap().value(QStringLiteral("spacing")).toReal()
                                               : Appearance::token("toolbar.itemSpacing").toReal();
    const auto gap = qMax<qreal>(0, spacing);
    if (m_rtl == rtl && m_arrangement == arrangement && m_spacing == gap)
        return;
    m_rtl = rtl;
    m_arrangement = arrangement;
    m_spacing = gap;
    // childrenChanged and polish maintain the action list. Scrolling and
    // animation frames need no rescan of unchanged children or layout hints.
    measure();
}

void ToolbarItems::watch(Action &action)
{
    auto *item = action.item.data();
    action.natural = item->size();
    for (auto signal : {&QQuickItem::implicitWidthChanged, &QQuickItem::implicitHeightChanged,
                        &QQuickItem::visibleChanged, &QQuickItem::widthChanged, &QQuickItem::heightChanged})
        action.connections.append(connect(item, signal, this, &ToolbarItems::measure));
    if (auto *context = qmlContext(item); context && context->isValid()) {
        for (const auto *key : {"Layout.preferredWidth", "Layout.preferredHeight", "Layout.minimumWidth",
                                "Layout.minimumHeight", "Layout.maximumWidth", "Layout.maximumHeight"}) {
            const QQmlProperty property(item, QString::fromLatin1(key), context);
            if (property.isValid() && property.hasNotifySignal()) {
                action.hints = property.object();
                const auto slot = metaObject()->method(metaObject()->indexOfSlot("measure()"));
                action.connections.append(connect(property.object(), property.property().notifySignal(), this, slot));
            }
        }
    }
}

void ToolbarItems::synchronize()
{
    if (m_busy) {
        polish();
        return;
    }
    QList<Action> current;
    const auto items = childItems();
    for (auto *item : items) {
        if (item->inherits("QQuickRepeater"))
            continue;
        auto it = std::find_if(m_actions.begin(), m_actions.end(), [item](const Action &a) { return a.item == item; });
        if (it != m_actions.end()) {
            current.append(*it);
            m_actions.erase(it);
        } else {
            Action action;
            action.item = item;
            watch(action);
            current.append(action);
        }
    }
    for (const auto &removed : std::as_const(m_actions)) {
        for (const auto &connection : removed.connections)
            disconnect(connection);
        if (!removed.item)
            continue;
        if (removed.managedWidth)
            removed.item->resetWidth();
        if (removed.managedHeight)
            removed.item->resetHeight();
    }
    m_actions = std::move(current);
    measure();
}

void ToolbarItems::measure()
{
    if (m_busy)
        return;
    QScopedValueRollback guard(m_busy, true);
    m_count = 0;
    m_used = 0;
    qreal cross = 0;
    for (auto &action : m_actions) {
        auto *item = action.item.data();
        if (!item || (!item->isVisible() && isVisible())) {
            action.size = {};
            continue;
        }
        auto measureAxis = [&action](const QString &axis, qreal implicit, qreal natural) {
            const auto read = [&action, &axis](const QString &key) {
                return action.hints ? action.hints->property((key + axis).toLatin1().constData()) : QVariant();
            };
            const auto preferred = read(QStringLiteral("preferred"));
            const auto minimum = read(QStringLiteral("minimum"));
            const auto maximum = read(QStringLiteral("maximum"));
            const qreal desired = preferred.isValid() && preferred.toReal() >= 0 ? preferred.toReal()
                                  : implicit > 0 ? qCeil(implicit) : natural;
            return qMax(minimum.toReal(), maximum.isValid() ? qMin(maximum.toReal(), desired) : desired);
        };
        if (!action.managedWidth)
            action.natural.setWidth(item->width());
        if (!action.managedHeight)
            action.natural.setHeight(item->height());
        action.size = {measureAxis(QStringLiteral("Width"), item->implicitWidth(), action.natural.width()),
                       measureAxis(QStringLiteral("Height"), item->implicitHeight(), action.natural.height())};
        m_used += m_vertical ? action.size.height() : action.size.width();
        cross = qMax(cross, m_vertical ? action.size.width() : action.size.height());
        ++m_count;
    }
    const qreal length = m_used + qMax(0, m_count - 1) * m_spacing;
    setImplicitSize(m_vertical ? cross : length, m_vertical ? length : cross);
    layout();
}

void ToolbarItems::layout()
{
    const auto mode = m_arrangement.toString();
    const auto alignment = m_arrangement.toMap().value(QStringLiteral("alignment"), m_arrangement);
    const bool between = mode == QStringLiteral("spaceBetween");
    const bool evenly = mode == QStringLiteral("spaceEvenly");
    const bool around = mode == QStringLiteral("spaceAround");
    const int gaps = m_count + (between ? -1 : evenly ? 1 : 0);
    const qreal gap = (between || evenly || around) && gaps > 0 ? qMax<qreal>(0, width() - m_used) / gaps : m_spacing;
    const qreal extra = qMax<qreal>(0, width() - m_used - gap * qMax(0, m_count - 1));
    qreal cursor = 0;
    if (!m_vertical) {
        if (alignment.toString() == QStringLiteral("end") || alignment.toInt() == Qt::AlignRight)
            cursor = extra;
        if (evenly || around || alignment.toString() == QStringLiteral("center") || alignment.toInt() == Qt::AlignHCenter)
            cursor = extra / 2;
    }
    for (auto &action : m_actions) {
        auto *item = action.item.data();
        if (!item || !action.size.isValid())
            continue;
        const qreal w = action.size.width(), h = action.size.height();
        if (item->width() != w) {
            action.managedWidth = true;
            item->setWidth(w);
        }
        if (item->height() != h) {
            action.managedHeight = true;
            item->setHeight(h);
        }
        const qreal x = m_vertical ? (width() - w) / 2 : (m_rtl ? width() - w - cursor : cursor);
        const qreal y = m_vertical ? cursor : (height() - h) / 2;
        item->setPosition({qRound64(x) * 1.0, qRound64(y) * 1.0});
        cursor += (m_vertical ? h : w) + gap;
    }
}

void ToolbarItems::geometryChange(const QRectF &geometry, const QRectF &previous)
{
    QQuickItem::geometryChange(geometry, previous);
    if (geometry.size() != previous.size() && !m_busy) {
        QScopedValueRollback guard(m_busy, true);
        layout();
    }
}

void ToolbarItems::updatePolish() { synchronize(); }

} // namespace md3e
