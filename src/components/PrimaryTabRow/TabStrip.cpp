#include "TabStrip.h"
#include "TabViewport.h"
#include "../Checkbox/InkDrawing.h"
#include "../HorizontalDivider/HorizontalDivider.h"
#include "../Tab/TabButton.h"
#include "../TabRowDefaults/TabRowDefaults.h"
#include "../TooltipBox/MessageItems.h"
#include <QAccessible>
#include <QQmlContext>
#include <QScopedValueRollback>

namespace md3e {

class TabDecoration final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(QQuickItem *item READ item NOTIFY itemChanged)
    Q_PROPERTY(QVariantList tabPositions READ positions NOTIFY positionsChanged)
    Q_PROPERTY(QVariant position READ selectedPosition NOTIFY positionsChanged)
    Q_PROPERTY(int selectedTabIndex READ index NOTIFY positionsChanged)
  public:
    explicit TabDecoration(QQuickItem *parent, const QString &name) : QQuickItem(parent), m_slot(new message::Slot(this))
    {
        setObjectName(name);
        connect(m_slot, &message::Slot::itemChanged, this, &TabDecoration::itemChanged);
        connect(m_slot, &message::Slot::measureChanged, this, &TabDecoration::fit);
        connect(this, &QQuickItem::widthChanged, this, &TabDecoration::fit);
    }
    QQuickItem *item() const { return m_slot->item(); }
    QVariantList positions() const { return m_positions; }
    int index() const { return m_index; }
    QVariant selectedPosition() const { return m_positions.value(m_index); }
    void setPositions(const QVariantList &positions, int index)
    {
        if (m_index == index && positions == m_positions) return;
        m_positions = positions;
        m_index = index;
        emit positionsChanged();
    }
    void install(QQuickItem *value) { m_slot->install(value); }
    void load(QQmlComponent *component)
    {
        m_slot->install(nullptr);
        m_slot->load(component);
        if (item()) item()->setParentItem(this);
        fit();
    }
  signals:
    void itemChanged();
    void positionsChanged();
  private:
    void fit()
    {
        if (m_busy) return;
        QScopedValueRollback guard(m_busy, true);
        if (item()) item()->setWidth(width());
        setHeight(item() ? item()->height() : 0);
    }
    message::Slot *const m_slot;
    QVariantList m_positions;
    int m_index = -1;
    bool m_busy = false;
};

TabStrip::TabStrip(bool primary, bool scrolling, QQuickItem *parent)
    : QQuickItem(parent), m_primary(primary), m_scrolling(scrolling), m_direction(new message::Direction(this)),
      m_background(new InkRect(this, {})), m_line(new TabDecoration(this, QStringLiteral("tabDivider"))),
      m_view(new TabViewport(this)), m_host(new QQuickItem(m_view->content())),
      m_mark(new TabDecoration(m_view->content(), QStringLiteral("tabIndicator"))),
      m_defaultState(scrolling ? new TabScrollState(this) : nullptr)
{
    setClip(true);
    if (scrolling) setScrollState(m_defaultState);
    m_line->install(new HorizontalDivider);
    if (primary) m_mark->install(new TabRowPrimaryIndicator);
    else m_mark->install(new TabRowSecondaryIndicator);
    connect(m_host, &QQuickItem::childrenChanged, this, &TabStrip::collect);
    connect(m_direction, &message::Direction::changed, this, &TabStrip::layout);
    connect(m_view, &TabViewport::changed, this, &TabStrip::publish);
    connect(m_line, &QQuickItem::heightChanged, this, [this] { m_line->setY(height() - m_line->height()); });
    connect(m_mark, &QQuickItem::heightChanged, this, [this] { m_mark->setY(height() - m_mark->height()); });
    connect(&m_motion, &QVariantAnimation::valueChanged, this, [this](const QVariant &value) { positionMark(value.toReal()); });
    connect(&m_motion, &QVariantAnimation::finished, this, [this] { positionMark(1); });
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &TabStrip::refresh);
    refresh();
    m_ready = true;
}

TabStrip::~TabStrip()
{
    disconnect(m_host, nullptr, this, nullptr);
    disconnect(m_view, nullptr, this, nullptr);
    for (const auto &item : std::as_const(m_items))
        if (item) disconnect(item, nullptr, this, nullptr);
    if (m_state) disconnect(m_state, nullptr, this, nullptr);
}

void TabStrip::classBegin()
{
    QQuickItem::classBegin();
    m_ready = false;
}

void TabStrip::componentComplete()
{
    QQuickItem::componentComplete();
    message::attached(this, "LayoutMirroring.childrenInherit", true);
    message::attached(this, "Accessible.role", int(QAccessible::PageTabList));
    message::attached(m_mark, "Accessible.ignored", true, this);
    m_direction->bind();
    collect();
    refresh();
    if (!m_defaultIndicator) m_mark->load(m_indicator);
    if (!m_defaultDivider) m_line->load(m_divider);
    if (m_state && m_state->property("value").toReal() != 0) {
        m_ready = true;
        restore();
    } else {
        reveal(m_index, true);
        m_ready = true;
        publish();
    }
}

QQmlListProperty<QObject> TabStrip::tabs() { return message::data(m_host); }

void TabStrip::setSelectedTabIndex(int value)
{
    if (value == m_index) return;
    m_index = value;
    if (m_ready) {
        updateMark();
        reveal(value, true);
    }
    emit selectedTabIndexChanged();
}

void TabStrip::setContainerColor(QColor value)
{
    if (!m_container.assign(value)) return;
    m_background->setColor(value);
    emit containerColorChanged();
}

void TabStrip::setContentColor(QColor value)
{
    if (m_ink.assign(value)) emit contentColorChanged();
}

QQmlComponent *TabStrip::indicator() const
{
    if (m_defaultIndicator) {
        if (auto *engine = qmlEngine(this)) {
            auto *defaults = engine->singletonInstance<TabRowDefaults *>("MD3E.Components", "TabRowDefaults");
            if (defaults) return m_primary ? defaults->primaryIndicator() : defaults->secondaryIndicator();
        }
    }
    return m_indicator;
}

QQmlComponent *TabStrip::divider() const { return m_divider; }

void TabStrip::setIndicator(QQmlComponent *value)
{
    if (!m_defaultIndicator && m_indicator == value) return;
    m_defaultIndicator = false;
    m_indicator.set(this, value);
    if (m_ready) m_mark->load(value);
    emit indicatorChanged();
}

void TabStrip::setDivider(QQmlComponent *value)
{
    if (!m_defaultDivider && m_divider == value) return;
    m_defaultDivider = false;
    m_divider.set(this, value);
    if (m_ready) m_line->load(value);
    emit dividerChanged();
}

void TabStrip::setEdgePadding(qreal value)
{
    if (!m_edge.assign(value)) return;
    layout();
    emit edgePaddingChanged();
}

void TabStrip::setMinTabWidth(qreal value)
{
    if (!m_minimum.assign(value)) return;
    layout();
    emit minTabWidthChanged();
}

void TabStrip::setScrollState(QObject *state)
{
    if (m_state == state) return;
    if (m_state) disconnect(m_state, nullptr, this, nullptr);
    m_state.set(this, state);
    if (state) {
        QQmlProperty(state, QStringLiteral("value")).connectNotifySignal(this, SLOT(restore()));
        connect(state, &QObject::destroyed, this, &TabStrip::scrollStateUpdated);
    }
    scrollStateUpdated();
}

void TabStrip::scrollStateUpdated()
{
    if (m_ready) {
        m_pending = m_state != nullptr;
        m_stateDirty = m_busy || m_publish;
        m_view->stop();
        if (m_stateDirty) {
            // Changing the state from a viewport notification must not mutate
            // the layout while its previous dimensions are being published.
            polish();
        } else {
            layout();
            restore();
        }
    }
    emit scrollStateChanged();
}

void TabStrip::refresh()
{
    if (!isComponentComplete()) return;
    if (m_ink.followsTheme() && m_ink.update(message::ink(m_primary ? "tabs.primaryContentColor" : "tabs.secondaryContentColor")))
        emit contentColorChanged();
    if (m_container.followsTheme() && m_container.update(message::ink("tabs.containerColor"))) {
        m_background->setColor(m_container.get());
        emit containerColorChanged();
    }
    if (m_edge.followsTheme() && m_edge.update(message::metric("tabs.edgePadding"))) emit edgePaddingChanged();
    if (m_minimum.followsTheme() && m_minimum.update(message::metric("tabs.minTabWidth"))) emit minTabWidthChanged();
    if (m_defaultDivider) static_cast<HorizontalDivider *>(m_line->item())->setColor(message::ink("tabs.dividerColor"));
    layout();
}

void TabStrip::collect()
{
    if (!isComponentComplete()) return;
    QList<QPointer<TabButton>> next;
    for (auto *child : m_host->childItems()) {
        auto *tab = qobject_cast<TabButton *>(child);
        if (!tab) continue;
        next.append(tab);
        if (m_items.contains(tab)) continue;
        tab->setStrip(this);
        connect(tab, &QQuickItem::implicitWidthChanged, this, &TabStrip::layout);
        connect(tab, &QQuickItem::implicitHeightChanged, this, &TabStrip::layout);
    }
    for (const auto &old : std::as_const(m_items)) {
        if (old && !next.contains(old)) {
            disconnect(old, nullptr, this, nullptr);
            old->setStrip(nullptr);
        }
    }
    if (next == m_items) return;
    m_items = std::move(next);
    layout();
    if (m_ready) polish();
}

void TabStrip::layout()
{
    if (m_busy || !isComponentComplete()) return;
    QScopedValueRollback guard(m_busy, true);
    const bool scroll = m_scrolling && m_state;
    const qreal edge = scroll ? qMax(0., edgePadding()) : 0, minimum = scroll ? qMax(0., minTabWidth()) : 0;
    qreal natural = edge * 2, widest = 0;
    for (const auto &item : std::as_const(m_items)) {
        if (!item) continue;
        natural += qMax(minimum, item->implicitWidth());
        widest = qMax(widest, item->implicitWidth());
    }
    setImplicitWidth(scroll ? natural : widest * m_items.size());
    const auto extent = scroll ? qMax(width(), natural) : width();
    qreal start = edge, h = message::metric("tabs.height");
    QVariantList positions;
    for (const auto &item : std::as_const(m_items)) {
        if (!item) continue;
        const auto w = scroll ? qMax(minimum, item->implicitWidth()) : width() / m_items.size();
        const auto x = m_direction->rtl() ? extent - start - w : start;
        item->setX(x);
        item->setWidth(w);
        h = qMax(h, item->implicitHeight());
        positions.append(QVariantMap{{"left", x}, {"right", x + w}, {"width", w}, {"contentWidth", item->measure(w)}});
        start += w;
    }
    setImplicitHeight(h);
    for (const auto &item : std::as_const(m_items)) if (item) item->setHeight(height());
    const bool becameReady = m_view->width() <= 0 && width() > 0;
    const bool changed = m_positions != positions || m_view->width() != width();
    m_positions = std::move(positions);
    m_background->setSize(size());
    m_line->setWidth(width());
    m_line->setY(height() - m_line->height());
    m_host->setSize({extent, height()});
    m_view->resize(size(), extent);
    updateMark();
    if (changed && m_ready && scroll && (!m_pending || becameReady)) polish();
}

void TabStrip::geometryChange(const QRectF &now, const QRectF &old)
{
    QQuickItem::geometryChange(now, old);
    if (now.size() != old.size()) layout();
}

void TabStrip::updateMark()
{
    m_mark->setPositions(m_positions, m_index);
    const auto pos = m_positions.value(m_index).toMap();
    const auto w = pos.value("width").toReal();
    const qreal targetWidth = m_primary ? qMin(w, qMax(message::metric("tabs.minIndicatorWidth"), pos.value("contentWidth").toReal())) : w;
    m_mark->setVisible(targetWidth > 0);
    m_mark->setY(height() - m_mark->height());
    const QRectF target(pos.value("left").toReal() + (w - targetWidth) / 2, 0, targetWidth, 0);
    if (m_target == target) return;
    m_motion.stop();
    m_from = QRectF(m_mark->x(), 0, m_mark->width(), 0);
    m_target = target;
    if (m_ready && isVisible() && window() && targetWidth > 0) {
        message::motion(m_motion, "tabs.spatialMotion", 0., 1.);
        m_motion.start();
    } else positionMark(1);
}

void TabStrip::positionMark(qreal progress)
{
    m_mark->setX(m_from.x() + (m_target.x() - m_from.x()) * progress);
    m_mark->setWidth(qMax(0., m_from.width() + (m_target.width() - m_from.width()) * progress));
}

void TabStrip::publish()
{
    if (!m_ready || !m_state || m_pending || m_publish) return;
    QScopedValueRollback guard(m_publish, true);
    if (m_state == m_defaultState) {
        m_defaultState->update(m_view->range(), m_view->moving());
        if (m_state != m_defaultState) return;
    }
    const auto x = m_direction->rtl() ? m_view->range() - m_view->offset() : m_view->offset();
    auto *state = scrollState();
    if (state->property("value").toReal() != x && m_state == state) state->setProperty("value", x);
}

void TabStrip::restore()
{
    if (!m_ready || !m_state || m_publish) return;
    m_pending = m_items.isEmpty() || width() <= 0;
    if (m_pending) return;
    const auto x = qBound(0., m_state->property("value").toReal(), m_view->range());
    m_view->scroll(m_direction->rtl() ? m_view->range() - x : x, false);
    publish();
}

void TabStrip::reveal(int index, bool center)
{
    if (!m_state) return;
    m_view->stop();
    const auto position = m_positions.value(index).toMap();
    if (position.isEmpty() || width() <= 0) return;
    const qreal left = position.value("left").toReal(), right = position.value("right").toReal();
    if (!center && left >= m_view->offset() && right <= m_view->offset() + width()) return;
    const auto x = center || right - left >= width() ? (left + right - width()) / 2
                   : left < m_view->offset() ? left : right - width();
    m_view->scroll(x, m_ready && isVisible() && isEnabled());
}

void TabStrip::revealFocus(TabButton *item) { reveal(m_items.indexOf(item), false); }

void TabStrip::updatePolish()
{
    collect();
    if (m_stateDirty) {
        m_stateDirty = false;
        layout();
    }
    if (m_pending) { restore(); return; }
    if (!m_state) return;
    for (auto *item : m_host->childItems()) {
        auto *tab = qobject_cast<TabButton *>(item);
        if (tab && tab->keyboardFocus() && tab != m_items.value(m_index)) {
            revealFocus(tab);
            return;
        }
    }
    reveal(m_index, true);
}

void TabStrip::navigate(TabButton *item, int key)
{
    const bool forward = key == Qt::Key_End || key == (m_direction->rtl() ? Qt::Key_Left : Qt::Key_Right);
    const int step = forward ? 1 : -1;
    int i = key == Qt::Key_Home ? 0 : key == Qt::Key_End ? m_items.size() - 1 : m_items.indexOf(item) + step;
    for (; i >= 0 && i < m_items.size(); i += step) {
        auto *tab = m_items[i].data();
        if (tab && tab->isEnabled() && tab->isVisible()) {
            tab->focusTab(forward ? Qt::TabFocusReason : Qt::BacktabFocusReason);
            return;
        }
    }
}

} // namespace md3e

#include "TabStrip.moc"
