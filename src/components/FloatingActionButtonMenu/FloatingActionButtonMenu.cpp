#include "FloatingActionButtonMenu.h"

#include "FabMenuButton.h"
#include "../Badge/ComponentSlot.h"
#include "../DropdownMenuPopup/MenuViewport.h"
#include "../FloatingActionButtonMenuItem/FloatingActionButtonMenuItem.h"

#include <QKeyEvent>
#include <QQuickWindow>
#include <QScopedValueRollback>

namespace md3e {

FloatingActionButtonMenu::FloatingActionButtonMenu(QQuickItem *parent)
    : QQuickItem(parent), m_direction(new message::Direction(this)), m_buttonSlot(new ComponentSlot(this)),
      m_view(new message::Viewport(this, false))
{
    // Put the trigger first in Quick's focus chain, but above the viewport in Z.
    m_buttonSlot->setObjectName(QStringLiteral("fabMenuButtonSlot"));
    m_buttonSlot->setZ(1);
    m_view->setObjectName(QStringLiteral("fabMenuViewport"));
    m_view->setEnabled(false);
    m_view->setVisible(false);
    connect(m_direction, &message::Direction::changed, this, &FloatingActionButtonMenu::layout);
    connect(m_buttonSlot, &QQuickItem::implicitWidthChanged, this, &FloatingActionButtonMenu::layout);
    connect(m_buttonSlot, &QQuickItem::implicitHeightChanged, this, &FloatingActionButtonMenu::layout);
    connect(m_view->contentItem(), &QQuickItem::childrenChanged, this, [this] {
        syncItems();
        // Repeater can call stackBefore() after inserting its delegate.
        polish();
    });
    connect(&m_animation, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) { applyStagger(v.toReal()); });
    connect(this, &QQuickItem::windowChanged, this, &FloatingActionButtonMenu::watchWindow);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &FloatingActionButtonMenu::layout);
    watchWindow(window());
    layout();
}

FloatingActionButtonMenu::~FloatingActionButtonMenu()
{
    disconnect(this, nullptr, this, nullptr);
    disconnect(m_focusChanged);
    disconnect(m_buttonDestroyed);
    if (m_focus)
        m_focus->removeEventFilter(this);
    disconnect(m_buttonSlot, nullptr, this, nullptr);
    disconnect(m_view->contentItem(), nullptr, this, nullptr);
    disconnect(m_direction, nullptr, this, nullptr);
    for (const auto &item : std::as_const(m_items)) {
        if (item)
            disconnect(item, nullptr, this, nullptr);
    }
}

void FloatingActionButtonMenu::componentComplete()
{
    QQuickItem::componentComplete();
    message::attached(this, "LayoutMirroring.childrenInherit", true);
    m_direction->bind();
    m_buttonSlot->setSource(m_button);
    syncItems();
    layout();
}

QQmlListProperty<QObject> FloatingActionButtonMenu::content() { return message::data(m_view->contentItem()); }

void FloatingActionButtonMenu::setButton(QQmlComponent *component)
{
    if (m_button == component)
        return;
    disconnect(m_buttonDestroyed);
    m_button.set(this, component);
    if (component)
        m_buttonDestroyed = connect(component, &QObject::destroyed, this, &FloatingActionButtonMenu::buttonChanged);
    if (isComponentComplete())
        m_buttonSlot->setSource(component);
    emit buttonChanged();
}

void FloatingActionButtonMenu::setHorizontalAlignment(int value)
{
    if (m_alignment == value)
        return;
    m_alignment = value;
    revealItems(false);
    layout();
    emit horizontalAlignmentChanged();
}

void FloatingActionButtonMenu::setExpanded(bool value)
{
    if (m_expanded == value)
        return;
    m_expanded = value;
    m_pendingFocus = false;
    if (!value) {
        if (m_focus && m_view->isAncestorOf(m_focus))
            focusButton();
        m_view->cancel();
    }
    m_view->setEnabled(value);
    const qreal target = value ? 1 : 0;
    m_animation.stop();
    if (isComponentComplete() && window() && m_stagger != target) {
        message::motion(m_animation, "fabMenu.staggerMotion", m_stagger, target);
        m_animation.start();
    } else {
        applyStagger(target);
    }
    emit expandedChanged();
}

void FloatingActionButtonMenu::applyStagger(qreal value)
{
    value = qBound<qreal>(0, value, 1);
    if (m_stagger == value)
        return;
    const bool wasOpen = m_stagger > 0.001;
    m_stagger = value;
    if (wasOpen != (value > 0.001))
        layout();
    if (qRound(m_items.size() * value) != m_revealedCount)
        revealItems(true);
    emit staggerChanged();
}

void FloatingActionButtonMenu::updatePolish() { syncItems(); }

void FloatingActionButtonMenu::syncItems()
{
    QList<QPointer<FloatingActionButtonMenuItem>> items;
    const auto children = m_view->contentItem()->childItems();
    for (auto *child : children) {
        auto *item = qobject_cast<FloatingActionButtonMenuItem *>(child);
        if (!item)
            continue;
        items.append(item);
        if (m_items.contains(item))
            continue;
        connect(item, &QQuickItem::implicitWidthChanged, this, &FloatingActionButtonMenu::layout);
        connect(item, &QQuickItem::widthChanged, this, &FloatingActionButtonMenu::layout);
        connect(item, &QQuickItem::heightChanged, this, &FloatingActionButtonMenu::layout);
        connect(item, &QQuickItem::visibleChanged, this, &FloatingActionButtonMenu::focusFirstWhenReady);
    }
    if (m_items == items)
        return;
    for (const auto &old : std::as_const(m_items)) {
        if (!old || items.contains(old))
            continue;
        disconnect(old, nullptr, this, nullptr);
        if (auto *item = qobject_cast<FloatingActionButtonMenuItem *>(old.data()))
            item->present(true, Qt::AlignRight, false);
    }
    m_items = std::move(items);
    revealItems(false);
    layout();
}

void FloatingActionButtonMenu::revealItems(bool animate)
{
    const int count = qRound(m_stagger * m_items.size());
    const int first = int(m_items.size()) - count;
    for (int i = 0; i < m_items.size(); ++i) {
        if (auto *item = m_items.at(i).data())
            item->present(i >= first, m_alignment, animate);
    }
    if (count != m_revealedCount) {
        m_revealedCount = count;
        emit revealedCountChanged();
    }
    focusFirstWhenReady();
}

void FloatingActionButtonMenu::geometryChange(const QRectF &geometry, const QRectF &previous)
{
    QQuickItem::geometryChange(geometry, previous);
    if (geometry.size() != previous.size())
        layout();
}

void FloatingActionButtonMenu::layout()
{
    if (m_layoutActive)
        return;
    QScopedValueRollback guard(m_layoutActive, true);
    const auto pad = message::metric("fabMenu.edgePadding");
    const auto gap = message::metric("fabMenu.itemGap");
    const auto closeGap = message::metric("fabMenu.closeGap");
    const bool show = m_stagger > 0.001 && !m_items.isEmpty();
    qreal listWidth = 0, listHeight = 0;
    // Measure full rows, not animated widths. An expanding lower row must not
    // move its neighbours or the fixed trigger.
    for (const auto &item : std::as_const(m_items)) {
        if (!item)
            continue;
        listWidth = qMax(listWidth, item->implicitWidth());
        if (listHeight > 0)
            listHeight += gap;
        item->setY(listHeight);
        listHeight += item->height();
    }
    const qreal triggerWidth = m_buttonSlot->implicitWidth(), triggerHeight = m_buttonSlot->implicitHeight();
    setImplicitSize(qMax(triggerWidth, show ? listWidth : 0) + 2 * pad,
                    triggerHeight + (show ? listHeight + closeGap : 0) + 2 * pad);
    const auto align = [this, pad](qreal w) {
        if (m_alignment & Qt::AlignHCenter)
            return (width() - w) / 2;
        return bool(m_alignment & Qt::AlignRight) != m_direction->rtl() ? width() - pad - w : pad;
    };
    m_buttonSlot->setPosition({align(triggerWidth), height() - pad - triggerHeight});
    m_view->setY(pad);
    const auto available = qMax<qreal>(0, m_buttonSlot->y() - closeGap - pad);
    m_view->setExtent({width(), available}, listHeight, m_direction->rtl());
    m_view->setClip(m_view->interactive());
    m_view->setVisible(show);
    if (!show)
        m_view->setContentY(0);
    for (const auto &item : std::as_const(m_items)) {
        if (item)
            item->setX(align(item->width()));
    }
}

void FloatingActionButtonMenu::watchWindow(QQuickWindow *window)
{
    disconnect(m_focusChanged);
    if (window)
        m_focusChanged = connect(window, &QQuickWindow::activeFocusItemChanged, this, &FloatingActionButtonMenu::updateFocus);
    updateFocus();
}

void FloatingActionButtonMenu::updateFocus()
{
    if (m_focus)
        m_focus->removeEventFilter(this);
    auto *active = window() ? window()->activeFocusItem() : nullptr;
    m_focus = active && isAncestorOf(active) ? active : nullptr;
    if (!m_focus || !m_buttonSlot->isAncestorOf(m_focus))
        m_pendingFocus = false;
    if (!m_focus)
        return;
    m_focus->installEventFilter(this);
    if (!m_view->interactive() || !m_view->isAncestorOf(m_focus))
        return;
    m_view->cancel();
    const qreal top = m_focus->mapToItem(m_view->contentItem(), QPointF()).y();
    if (top < m_view->contentY())
        m_view->setContentY(top);
    else if (top + m_focus->height() > m_view->contentY() + m_view->height())
        m_view->setContentY(top + m_focus->height() - m_view->height());
}

void FloatingActionButtonMenu::focusButton()
{
    auto *item = m_buttonSlot->item();
    if (!item || !item->isVisible() || !item->isEnabled())
        return;
    auto *target = item->activeFocusOnTab() ? item : item->nextItemInFocusChain();
    if (target && (item == target || item->isAncestorOf(target))) {
        const bool keyboard = m_focus && m_focus->property("visualFocus").toBool();
        target->forceActiveFocus(keyboard ? Qt::BacktabFocusReason : Qt::MouseFocusReason);
    }
}

bool FloatingActionButtonMenu::focusItem(int index, int step)
{
    for (int i = index; i >= 0 && i < m_items.size(); i += step) {
        const auto &item = m_items.at(i);
        if (!item || !item->isEnabled())
            continue;
        if (index == 0 && step == 1 && (!item->revealed() || item->alpha() <= 0.005)) {
            m_pendingFocus = true;
            return true;
        }
        if (item->m_button->isEnabled() && item->m_button->isVisible()) {
            m_pendingFocus = false;
            item->m_button->forceActiveFocus(step > 0 ? Qt::TabFocusReason : Qt::BacktabFocusReason);
            return true;
        }
    }
    return false;
}

void FloatingActionButtonMenu::focusFirstWhenReady()
{
    if (m_pendingFocus && m_expanded && m_focus && m_buttonSlot->isAncestorOf(m_focus))
        focusItem(0, 1);
}

bool FloatingActionButtonMenu::eventFilter(QObject *object, QEvent *event)
{
    if (object != m_focus || !m_expanded || event->type() != QEvent::KeyPress)
        return false;
    const auto *key = static_cast<QKeyEvent *>(event);
    if (key->modifiers() & (Qt::AltModifier | Qt::ControlModifier | Qt::MetaModifier))
        return false;
    const bool forward = key->key() == Qt::Key_Down || (key->key() == Qt::Key_Tab && !(key->modifiers() & Qt::ShiftModifier));
    const bool back = key->key() == Qt::Key_Up || key->key() == Qt::Key_Backtab
        || (key->key() == Qt::Key_Tab && (key->modifiers() & Qt::ShiftModifier));
    if (!forward && !back)
        return false;
    if (m_buttonSlot->isAncestorOf(m_focus))
        return forward && focusItem(0, 1);
    for (int i = 0; i < m_items.size(); ++i) {
        if (!m_items[i] || !m_items[i]->isAncestorOf(m_focus))
            continue;
        if (forward)
            return focusItem(i + 1, 1);
        if (!focusItem(i - 1, -1))
            focusButton();
        return true;
    }
    return false;
}

} // namespace md3e
