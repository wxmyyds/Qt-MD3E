#include "ButtonInput.h"

#include "Appearance.h"
#include "ButtonSurface.h"

#include <QCursor>
#include <QGuiApplication>
#include <QMetaMethod>
#include <QQmlContext>
#include <QQmlProperty>
#include <QStyleHints>

namespace md3e {

namespace {
constexpr auto sourceKeys = std::array{"hovered", "focused", "pressed"};
}

ButtonInput::ButtonInput(QQuickItem *parent) : QQuickItem(parent), m_background(new ButtonSurface(this))
{
    setAcceptedMouseButtons(Qt::LeftButton);
    setAcceptTouchEvents(true);
    setAcceptHoverEvents(true);
    setFocusPolicy(Qt::StrongFocus);
#if QT_CONFIG(cursor)
    setCursor(Qt::PointingHandCursor);
#endif
    m_background->setTokens(Appearance::token("button").value<QObject *>());
    m_background->setShapeMotion(Appearance::token("animation.expressiveEffects").value<QObject *>());
    m_background->setReady(true);
    connect(this, &QQuickItem::activeFocusChanged, this, &ButtonInput::updateFocus);
    connect(this, &QQuickItem::visibleChanged, this, &ButtonInput::updateAvailability);
    connect(this, &QQuickItem::enabledChanged, this, &ButtonInput::updateAvailability);
    connect(this, &ButtonInput::hoveredChanged, this, &ButtonInput::updateSource);
    connect(this, &ButtonInput::visualFocusChanged, this, &ButtonInput::updateSource);
    connect(this, &ButtonInput::downChanged, this, &ButtonInput::updateSource);
    m_holdTimer.setSingleShot(true);
    connect(&m_holdTimer, &QTimer::timeout, this, [this] {
        if (m_pressed) {
            m_held = true;
            emit pressAndHold();
        }
    });
    m_animateTimer.setSingleShot(true);
    connect(&m_animateTimer, &QTimer::timeout, this, [this] {
        if (m_device == Device::Program)
            end(true);
    });
}

ButtonInput::~ButtonInput()
{
    // QQuickItem clears focus while detaching, after ButtonInput's members
    // are gone. Neither the input nor its surface may read that state then.
    disconnect(this, nullptr, this, nullptr);
    disconnect(this, nullptr, m_background, nullptr);
    releaseSource();
}

QQuickItem *ButtonInput::backgroundItem() const { return m_background; }

void ButtonInput::classBegin()
{
    QQuickItem::classBegin();
    m_background->setReady(false);
}

void ButtonInput::componentComplete()
{
    QQuickItem::componentComplete();
    initializeAttached();
}

void ButtonInput::initializeAttached()
{
    if (auto *context = qmlContext(this)) {
        m_source.set(this, m_source);
        QQmlProperty::write(this, QStringLiteral("LayoutMirroring.childrenInherit"), true, context);
        QQmlProperty(this, QStringLiteral("LayoutMirroring.enabled"), context)
            .connectNotifySignal(this, SLOT(updateMirrored()));
        updateMirrored();
        const QQmlProperty role(this, QStringLiteral("Accessible.role"), context);
        if (role.isValid()) {
            if (role.read().toInt() == QAccessible::NoRole)
                role.write(int(m_accessibleRole));
            connect(role.object(), SIGNAL(pressAction()), this, SLOT(activateAccessible()));
        }
        const QQmlProperty name(this, QStringLiteral("Accessible.name"), context);
        if (name.isValid() && !m_name.isEmpty() && name.read().toString().isEmpty())
            name.write(m_name);
        setLayoutMinimum(m_minimum);
    }
    m_background->setReady(true);
}

void ButtonInput::setLayoutMinimum(const QSizeF &size)
{
    m_minimum = size;
    if (!size.isValid() || !isComponentComplete())
        return;
    if (auto *context = qmlContext(this); context && context->isValid()) {
        QQmlProperty::write(this, QStringLiteral("Layout.minimumWidth"), size.width(), context);
        QQmlProperty::write(this, QStringLiteral("Layout.minimumHeight"), size.height(), context);
    }
}

void ButtonInput::setAccessibleRole(QAccessible::Role role)
{
    m_accessibleRole = role;
    if (auto *context = qmlContext(this); isComponentComplete() && context && context->isValid())
        QQmlProperty::write(this, QStringLiteral("Accessible.role"), int(role), context);
}

void ButtonInput::setAccessibleName(const QString &name)
{
    if (name == m_name)
        return;
    if (auto *context = qmlContext(this); isComponentComplete() && context && context->isValid()) {
        const QQmlProperty prop(this, QStringLiteral("Accessible.name"), context);
        if (prop.isValid() && prop.read().toString() == m_name)
            prop.write(name);
    }
    m_name = name;
}

void ButtonInput::activateAccessible() { click(); }

void ButtonInput::updateMirrored()
{
    auto *context = qmlContext(this);
    if (!context || !context->isValid()) return;
    const bool rtl = QQmlProperty::read(this, QStringLiteral("LayoutMirroring.enabled"), context).toBool();
    if (m_mirrored == rtl)
        return;
    m_mirrored = rtl;
    emit mirroredChanged();
}

void ButtonInput::setBackgroundInsets(const QMarginsF &insets)
{
    if (m_insets == insets)
        return;
    m_insets = insets;
    resizeBackground();
    emit insetChanged();
}

void ButtonInput::resizeBackground()
{
    m_background->setPosition({m_insets.left(), m_insets.top()});
    m_background->setSize({qMax<qreal>(0, width() - m_insets.left() - m_insets.right()),
                           qMax<qreal>(0, height() - m_insets.top() - m_insets.bottom())});
}

void ButtonInput::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size())
        resizeBackground();
}

void ButtonInput::setInteractionSource(QObject *source)
{
    if (m_source == source)
        return;
    releaseSource();
    m_source.set(this, source);
    if (source) {
        m_sourceDestroyed = connect(source, &QObject::destroyed, this, [this] {
            m_source.set(this, nullptr);
            emit interactionSourceChanged();
        });
        for (size_t i = 0; i < sourceKeys.size(); ++i)
            m_previous[i] = source->property(sourceKeys[i]);
        updateSource();
    }
    emit interactionSourceChanged();
}

void ButtonInput::releaseSource()
{
    disconnect(m_sourceDestroyed);
    const auto previous = m_previous;
    auto source = m_source;
    m_source.set(this, nullptr);
    for (size_t i = 0; source && i < sourceKeys.size(); ++i) {
        if (previous[i].isValid())
            source->setProperty(sourceKeys[i], previous[i]);
    }
}

void ButtonInput::updateSource()
{
    const std::array states{isEnabled() && hovered(), isEnabled() && visualFocus(), isEnabled() && down()};
    // A QObject metacall, unlike assigning from QML, leaves existing bindings
    // attached so the publisher's original properties keep working on detach.
    for (size_t i = 0; m_source && i < sourceKeys.size(); ++i) {
        if (m_previous[i].isValid() && m_source->property(sourceKeys[i]).toBool() != states[i])
            m_source->setProperty(sourceKeys[i], states[i]);
    }
}

void ButtonInput::setHoverEnabled(bool value)
{
    if (acceptHoverEvents() == value)
        return;
    setAcceptHoverEvents(value);
    if (!value)
        setHovered(false);
    emit hoverEnabledChanged();
}

void ButtonInput::setHovered(bool value)
{
    if (m_hovered == value)
        return;
    m_hovered = value;
    emit hoveredChanged();
}

void ButtonInput::setPressed(bool value)
{
    if (m_pressed == value)
        return;
    m_pressed = value;
    if (!m_explicitDown) {
        const QPointer<ButtonInput> guard(this);
        const auto id = m_pressId;
        updateDown(value);
        if (!guard || m_pressId != id || m_pressed != value)
            return;
    }
    emit pressedChanged();
}

void ButtonInput::setDown(bool value)
{
    m_explicitDown = true;
    updateDown(value);
}

void ButtonInput::resetDown()
{
    m_explicitDown = false;
    updateDown(m_pressed);
}

void ButtonInput::updateDown(bool value)
{
    if (m_down == value)
        return;
    m_down = value;
    emit downChanged();
}

void ButtonInput::updateAvailability()
{
    if (!isEnabled() || !isVisible()) {
        cancel();
        setHovered(false);
    }
    updateFocus();
    updateSource();
}

void ButtonInput::setFocusReason(Qt::FocusReason reason)
{
    if (m_reason == reason)
        return;
    m_reason = reason;
    updateFocus();
    emit focusReasonChanged();
}

void ButtonInput::updateFocus()
{
    if (!isVisible() && (hasActiveFocus() || hasFocus())) {
        auto *scope = parentItem();
        if (scope && scope->isFocusScope())
            scope->setFocus(false);
        else
            setFocus(false);
    }
    const bool visual = isVisible() && isEnabled() && hasActiveFocus()
        && (m_reason == Qt::TabFocusReason || m_reason == Qt::BacktabFocusReason || m_reason == Qt::ShortcutFocusReason);
    if (m_visualFocus == visual)
        return;
    m_visualFocus = visual;
    emit visualFocusChanged();
}

void ButtonInput::focusInEvent(QFocusEvent *event)
{
    QQuickItem::focusInEvent(event);
    setFocusReason(event->reason());
    updateFocus();
}

void ButtonInput::focusOutEvent(QFocusEvent *event)
{
    QQuickItem::focusOutEvent(event);
    setFocusReason(event->reason());
    if (m_device == Device::Keyboard)
        cancel();
    updateFocus();
}

bool ButtonInput::begin(Device device, const QPointF &position)
{
    if (m_device != Device::None || !isEnabled() || !isVisible() || !m_background->valid())
        return false;
    // Notifications during begin() can cancel this press and even start
    // another one on the same device (e.g. animateClick in onCanceled).
    const auto id = ++m_pressId;
    const QPointer<ButtonInput> guard(this);
    const auto current = [&] { return guard && m_pressId == id && m_device == device; };
    m_device = device;
    m_held = false;
    const QPointF previous = m_press;
    m_press = position;
    if (previous.x() != position.x())
        emit pressXChanged();
    if (!current())
        return false;
    if (previous.y() != position.y())
        emit pressYChanged();
    if (!current())
        return false;
    if (device == Device::Mouse || device == Device::Touch) {
        setFocusReason(Qt::MouseFocusReason);
        if (!current())
            return false;
        if (focusPolicy() & Qt::ClickFocus)
            forceActiveFocus(Qt::MouseFocusReason);
        if (!current())
            return false;
        if (isSignalConnected(QMetaMethod::fromSignal(&ButtonInput::pressAndHold)))
            m_holdTimer.start(QGuiApplication::styleHints()->mousePressAndHoldInterval());
    }
    setPressed(true);
    if (!current())
        return false;
    emit pressed();
    return current();
}

void ButtonInput::move(const QPointF &position)
{
    if ((position - m_press).manhattanLength() > QGuiApplication::styleHints()->startDragDistance())
        m_holdTimer.stop();
    setPressed(contains(position));
}

void ButtonInput::end(bool inside)
{
    const bool activate = inside && m_pressed && isEnabled() && isVisible() && m_background->valid();
    const bool held = m_held;
    m_holdTimer.stop();
    m_animateTimer.stop();
    m_device = Device::None;
    m_touchId = -1;
    const QPointer<ButtonInput> guard(this);
    setPressed(false);
    if (!guard)
        return;
    if (!activate) {
        emit canceled();
        return;
    }
    emit released();
    if (guard && !held)
        emit clicked();
}

void ButtonInput::cancel()
{
    if (m_device != Device::None)
        end(false);
}

void ButtonInput::click()
{
    if (begin(Device::Program, boundingRect().center()))
        end(true);
}

void ButtonInput::animateClick()
{
    if (m_device == Device::Program || begin(Device::Program, boundingRect().center()))
        m_animateTimer.start(100);
}

void ButtonInput::keyPressEvent(QKeyEvent *event)
{
    const int key = event->key();
    if (key != Qt::Key_Space && key != Qt::Key_Return && key != Qt::Key_Enter) {
        QQuickItem::keyPressEvent(event);
        return;
    }
    event->accept();
    setFocusReason(Qt::TabFocusReason);
    if (event->isAutoRepeat())
        return;
    if (key == Qt::Key_Space)
        begin(Device::Keyboard, boundingRect().center());
    else
        click();
}

void ButtonInput::keyReleaseEvent(QKeyEvent *event)
{
    const int key = event->key();
    if (key != Qt::Key_Space && key != Qt::Key_Return && key != Qt::Key_Enter) {
        QQuickItem::keyReleaseEvent(event);
        return;
    }
    event->accept();
    if (!event->isAutoRepeat() && key == Qt::Key_Space && m_device == Device::Keyboard)
        end(true);
}

void ButtonInput::mousePressEvent(QMouseEvent *event)
{
    event->setAccepted(event->button() == Qt::LeftButton && begin(Device::Mouse, event->position()));
}

void ButtonInput::mouseDoubleClickEvent(QMouseEvent *event)
{
    mousePressEvent(event);
    if (event->isAccepted() && isSignalConnected(QMetaMethod::fromSignal(&ButtonInput::doubleClicked))) {
        m_held = true;
        emit doubleClicked();
    }
}

void ButtonInput::mouseMoveEvent(QMouseEvent *event)
{
    if (m_device == Device::Mouse)
        move(event->position());
}

void ButtonInput::mouseReleaseEvent(QMouseEvent *event)
{
    if (m_device == Device::Mouse && event->button() == Qt::LeftButton)
        end(contains(event->position()));
}

void ButtonInput::mouseUngrabEvent()
{
    if (m_device == Device::Mouse)
        cancel();
}

void ButtonInput::touchEvent(QTouchEvent *event)
{
    if (event->type() == QEvent::TouchCancel) {
        touchUngrabEvent();
        return;
    }
    for (const auto &point : event->points()) {
        if (m_device == Device::None && point.state() == QEventPoint::Pressed && contains(point.position())) {
            if (begin(Device::Touch, point.position()))
                m_touchId = point.id();
        }
        if (m_device != Device::Touch || point.id() != m_touchId)
            continue;
        event->accept();
        if (point.state() == QEventPoint::Updated)
            move(point.position());
        else if (point.state() == QEventPoint::Released)
            end(contains(point.position()));
        return;
    }
    event->ignore();
}

void ButtonInput::touchUngrabEvent()
{
    if (m_device == Device::Touch)
        cancel();
}

void ButtonInput::hoverEnterEvent(QHoverEvent *event)
{
    // Propagate to ancestor hover regions (menu groups, tooltips). Quick
    // still tracks this leaf and does not deliver the event to siblings.
    hoverMoveEvent(event);
}

void ButtonInput::hoverMoveEvent(QHoverEvent *event)
{
    setHovered(isEnabled() && contains(event->position()));
    event->ignore();
}

void ButtonInput::hoverLeaveEvent(QHoverEvent *) { setHovered(false); }

} // namespace md3e
