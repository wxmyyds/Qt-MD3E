#include "ToolbarNavigation.h"

#include <QQmlContext>
#include <QQmlProperty>
#include <QQuickWindow>

namespace md3e {
namespace {

void collect(QQuickItem *item, QList<QQuickItem *> &result)
{
    if (item->property("cursorPosition").isValid() || item->property("pressed").isValid()
            || (item->activeFocusOnTab() && !item->isFocusScope())) {
        result.append(item);
        return;
    }
    for (auto *child : item->childItems())
        collect(child, result);
}

bool keyboardFocus(QQuickItem *item)
{
    const auto reason = item->property("focusReason").toInt();
    return item->property("visualFocus").toBool() || reason == Qt::TabFocusReason
        || reason == Qt::BacktabFocusReason || reason == Qt::ShortcutFocusReason;
}

} // namespace

ToolbarNavigation::ToolbarNavigation(QQuickItem *parent, bool vertical) : BarItem(parent), m_vertical(vertical)
{
    connect(this, &QQuickItem::windowChanged, this, &ToolbarNavigation::trackWindow);
    connect(this, &BarItem::pointerPressed, this, [this] { m_keyboard = false; });
    trackWindow(window());
}

ToolbarNavigation::~ToolbarNavigation()
{
    disconnect(m_focusConnection);
    while (!m_ignored.isEmpty())
        releaseControl(m_ignored.constBegin().key(), true);
}

void ToolbarNavigation::trackWindow(QQuickWindow *window)
{
    disconnect(m_focusConnection);
    m_previous.clear();
    if (window)
        m_focusConnection = connect(window, &QQuickWindow::activeFocusItemChanged, this, [this, window] {
            auto *item = window->activeFocusItem();
            if (item && isAncestorOf(item)) {
                m_previous = item;
                m_keyboard = keyboardFocus(item);
            } else if (item && item->parentItem()) {
                m_previous.clear();
            }
        });
}

void ToolbarNavigation::setTargets(const QList<QQuickItem *> &targets, QQuickItem *fallback)
{
    m_targets = targets;
    m_fallback = fallback;
}

void ToolbarNavigation::expose(QQuickItem *group, bool available)
{
    const bool changed = m_hidden.contains(group) == available;
    if (changed) {
        if (available)
            m_hidden.remove(group);
        else
            m_hidden.insert(group);
        if (m_previous && m_previous->hasActiveFocus() && group->isAncestorOf(m_previous))
            m_keyboard = keyboardFocus(m_previous) || m_keyboard;
        group->setEnabled(available);
        if (!m_reconcilePending) {
            m_reconcilePending = true;
            QMetaObject::invokeMethod(this, &ToolbarNavigation::reconcile, Qt::QueuedConnection);
        }
    }
    if (!available || !m_ignored.isEmpty()) {
        QList<QQuickItem *> controls;
        collect(group, controls);
        for (auto *control : controls) {
            if (m_ignored.contains(control) != available)
                continue;
            if (available) {
                releaseControl(control, true);
                continue;
            }
            auto *context = qmlContext(control);
            if (!context || !context->isValid())
                continue;
            const QQmlProperty ignored(control, QStringLiteral("Accessible.ignored"), context);
            if (!ignored.isValid())
                continue;
            auto &entry = m_ignored[control];
            entry.previous = ignored.read().toBool();
            entry.connections << connect(control, &QObject::destroyed, this, [this, control] {
                releaseControl(control, false);
            });
            // A whole row can leave the toolbar without its controls being destroyed.
            for (auto *item = control; item && item != group; item = item->parentItem()) {
                entry.connections << connect(item, &QQuickItem::parentChanged, this, [this, group, control] {
                    if (!group->isAncestorOf(control))
                        releaseControl(control, true);
                });
            }
            ignored.write(true);
        }
    }
}

void ToolbarNavigation::releaseControl(QQuickItem *control, bool restore)
{
    const auto entry = m_ignored.take(control);
    if (entry.connections.isEmpty())
        return;
    for (const auto &connection : entry.connections)
        disconnect(connection);
    if (restore) {
        if (auto *context = qmlContext(control); context && context->isValid())
            QQmlProperty::write(control, QStringLiteral("Accessible.ignored"), entry.previous, context);
    }
}

bool ToolbarNavigation::exposed(QQuickItem *item) const
{
    for (auto *p = item; p && p != this; p = p->parentItem()) {
        if (m_hidden.contains(p))
            return false;
    }
    return isVisible() && isEnabled();
}

QList<QQuickItem *> ToolbarNavigation::controls() const
{
    QList<QQuickItem *> result;
    for (auto *target : m_targets)
        collect(target, result);
    result.removeIf([this](auto *item) { return !item->isVisible() || !item->isEnabled() || !exposed(item); });
    return result;
}

void ToolbarNavigation::reconcile()
{
    m_reconcilePending = false;
    if (!m_previous || !isAncestorOf(m_previous) || exposed(m_previous))
        return;
    const auto available = controls();
    for (auto *item : available) {
        if (m_fallback && exposed(m_fallback) && !m_fallback->isAncestorOf(item))
            continue;
        item->forceActiveFocus(m_keyboard ? Qt::TabFocusReason : Qt::OtherFocusReason);
        return;
    }
    auto *next = m_previous->nextItemInFocusChain(true);
    if (next && !isAncestorOf(next))
        next->forceActiveFocus(Qt::OtherFocusReason);
    else
        m_previous->setFocus(false);
    m_previous.clear();
}

void ToolbarNavigation::keyPressEvent(QKeyEvent *event)
{
    auto *focus = window() ? window()->activeFocusItem() : nullptr;
    const auto forward = m_vertical ? Qt::Key_Down : (mirrored() ? Qt::Key_Left : Qt::Key_Right);
    const auto backward = m_vertical ? Qt::Key_Up : (mirrored() ? Qt::Key_Right : Qt::Key_Left);
    if (!focus || focus->property("cursorPosition").isValid() || (event->key() != forward && event->key() != backward)
        || (event->modifiers() & (Qt::ControlModifier | Qt::AltModifier | Qt::MetaModifier))) {
        event->ignore();
        return;
    }
    const auto available = controls();
    const auto index = available.indexOf(focus);
    if (index < 0) {
        event->ignore();
        return;
    }
    const bool advancing = event->key() == forward;
    const auto next = (index + (advancing ? 1 : -1) + available.size()) % available.size();
    available[next]->forceActiveFocus(advancing ? Qt::TabFocusReason : Qt::BacktabFocusReason);
    m_keyboard = true;
    event->accept();
}

} // namespace md3e
