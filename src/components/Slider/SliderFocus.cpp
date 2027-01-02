#include "SliderFocus.h"

#include <QAccessible>
#include <QKeyEvent>
#include <QQmlProperty>

namespace md3e {

SliderFocus::SliderFocus(QQuickItem *parent) : QQuickItem(parent)
{
    setFocusPolicy(Qt::StrongFocus);
    connect(this, &QQuickItem::enabledChanged, this, &SliderFocus::updateAccessible);
    connect(this, &QQuickItem::activeFocusChanged, this, &SliderFocus::updateAccessible);
}

void SliderFocus::installAccessibility(QQmlContext *context)
{
    const QQmlProperty role(this, QStringLiteral("Accessible.role"), context);
    if (!role.isValid())
        return;
    role.write(int(QAccessible::Slider));
    m_accessible = role.object();
    connect(m_accessible, SIGNAL(increaseAction()), this, SLOT(increase()));
    connect(m_accessible, SIGNAL(decreaseAction()), this, SLOT(decrease()));
    updateAccessible();
}

void SliderFocus::updateAccessible()
{
    if (!m_accessible)
        return;
    m_accessible->setProperty("focusable", isEnabled());
    m_accessible->setProperty("focused", hasActiveFocus());
    m_accessible->setProperty("description", QString::number(m_value, 'g', QLocale::FloatingPointShortest));
}

void SliderFocus::setName(const QString &name)
{
    if (m_accessible)
        m_accessible->setProperty("name", name);
}

void SliderFocus::setBounds(SliderScale *scale, qreal value, qreal low, qreal high, bool vertical, bool reverse)
{
    m_scale = scale;
    m_vertical = vertical;
    m_reverse = reverse;
    if (m_value == value && m_low == low && m_high == high)
        return;
    m_value = value;
    m_low = low;
    m_high = high;
    updateAccessible();
    emit boundsChanged();
}

void SliderFocus::setVisualFocus(bool value)
{
    if (m_visualFocus == value)
        return;
    m_visualFocus = value;
    emit visualFocusChanged();
}

void SliderFocus::takePointerFocus()
{
    forceActiveFocus(Qt::MouseFocusReason);
    setVisualFocus(false);
}

void SliderFocus::focusInEvent(QFocusEvent *event)
{
    QQuickItem::focusInEvent(event);
    const auto reason = event->reason();
    setVisualFocus(reason == Qt::TabFocusReason || reason == Qt::BacktabFocusReason || reason == Qt::ShortcutFocusReason);
}

void SliderFocus::focusOutEvent(QFocusEvent *event)
{
    QQuickItem::focusOutEvent(event);
    m_space = false;
    setVisualFocus(false);
}

void SliderFocus::move(int direction, bool large)
{
    if (!isEnabled() || !isVisible() || !m_scale)
        return;
    const qreal next = m_scale->_snap(m_value + direction * m_scale->_stepDelta(large), m_low, m_high);
    if (next != m_value)
        emit adjust(next);
}

void SliderFocus::keyPressEvent(QKeyEvent *event)
{
    const int key = event->key();
    if (!isEnabled() || !isVisible() || !m_scale || (m_vertical && (key == Qt::Key_Right || key == Qt::Key_Left))) {
        event->ignore();
        return;
    }
    int direction = 0;
    switch (key) {
    case Qt::Key_Space:
    case Qt::Key_Home:
    case Qt::Key_End: break;
    case Qt::Key_Up:
    case Qt::Key_PageUp: direction = m_vertical && !m_reverse ? -1 : 1; break;
    case Qt::Key_Down:
    case Qt::Key_PageDown: direction = m_vertical && !m_reverse ? 1 : -1; break;
    case Qt::Key_Right: direction = m_reverse ? -1 : 1; break;
    case Qt::Key_Left: direction = m_reverse ? 1 : -1; break;
    default: event->ignore(); return;
    }
    event->accept();
    const auto *scale = m_scale.data();
    setVisualFocus(true);
    // A visual-focus handler can transfer focus or replace the bound state.
    if (!hasActiveFocus() || !isEnabled() || !isVisible() || m_scale != scale)
        return;
    if (key == Qt::Key_Space) {
        m_space = true;
    } else if (direction) {
        move(direction, m_space || key == Qt::Key_PageUp || key == Qt::Key_PageDown || (event->modifiers() & Qt::ShiftModifier));
    } else {
        const qreal next = key == Qt::Key_Home ? m_low : m_high;
        if (next != m_value)
            emit adjust(next);
    }
}

void SliderFocus::keyReleaseEvent(QKeyEvent *event)
{
    if (event->key() != Qt::Key_Space) {
        event->ignore();
        return;
    }
    if (!event->isAutoRepeat())
        m_space = false;
    event->accept();
}

} // namespace md3e
