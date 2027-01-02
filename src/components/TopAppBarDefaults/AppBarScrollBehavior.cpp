#include "AppBarScrollBehavior.h"
#include "../Button/ButtonDrawing.h"
#include "Appearance.h"

#include <QQmlInfo>
#include <QQmlProperty>

namespace md3e {

AppBarScrollBehavior::AppBarScrollBehavior(QObject *parent)
    : AppBarScrollBehavior(EnterAlways, Appearance::token("animation.expressiveEffects").value<QObject *>(), false, parent)
{
}

AppBarScrollBehavior::AppBarScrollBehavior(Mode mode, QObject *spec, bool requireSnap, QObject *parent)
    : QObject(parent), m_mode(mode), m_requireSnap(requireSnap)
{
    setSnapAnimationSpec(spec);
    connect(&m_snap, &QVariantAnimation::valueChanged, this, [this](const QVariant &value) {
        if (m_state)
            m_state->setPosition(value.toReal());
    });
}

void AppBarScrollBehavior::componentComplete()
{
    m_ready = true;
    attach();
}

void AppBarScrollBehavior::setFlickable(QQuickItem *view)
{
    if (m_view == view)
        return;
    if (view && !view->property("contentY").isValid()) {
        qmlWarning(this) << "flickable must be a Flickable";
        return;
    }
    if (m_view)
        disconnect(m_view, nullptr, this, nullptr);
    m_view = view;
    if (view) {
        // Flickable has no public C++ type. Observe its public Qt Quick API.
        for (const auto *name : {"contentY", "originY", "topMargin", "bottomMargin", "contentHeight", "height"})
            QQmlProperty(view, QString::fromLatin1(name)).connectNotifySignal(this, SLOT(scroll()));
        connect(view, SIGNAL(movementStarted()), this, SLOT(stop()));
        connect(view, SIGNAL(movementEnded()), this, SLOT(_settle()));
        connect(view, &QObject::destroyed, this, [this] {
            m_view.clear();
            attach();
            emit flickableChanged();
        });
    }
    attach();
    emit flickableChanged();
}

void AppBarScrollBehavior::setCanScroll(bool value)
{
    if (m_canScroll == value)
        return;
    m_canScroll = value;
    attach();
    emit canScrollChanged();
}

void AppBarScrollBehavior::setReverseLayout(bool value)
{
    if (m_reverse == value)
        return;
    m_reverse = value;
    attach();
    emit reverseLayoutChanged();
}

void AppBarScrollBehavior::setSnapAnimationSpec(QObject *spec)
{
    if (!spec && m_requireSnap) {
        spec = Appearance::token("animation.expressiveEffects").value<QObject *>();
        qmlWarning(this) << "FloatingToolbarScrollBehavior.snapAnimationSpec must not be null";
    }
    if (m_spec == spec)
        return;
    if (m_spec)
        disconnect(m_spec, nullptr, this, nullptr);
    m_spec = spec;
    if (!spec)
        stop();
    else
        connect(spec, &QObject::destroyed, this, [this] {
            m_spec.clear();
            if (m_requireSnap)
                setSnapAnimationSpec(Appearance::token("animation.expressiveEffects").value<QObject *>());
            else {
                stop();
                emit snapAnimationSpecChanged();
            }
        });
    emit snapAnimationSpecChanged();
}

void AppBarScrollBehavior::setBarState(AppBarScrollState *state)
{
    if (m_state == state)
        return;
    if (m_state)
        disconnect(m_state, nullptr, this, nullptr);
    m_state.set(this, state);
    if (state) {
        connect(state, &AppBarScrollState::positionChanged, this, &AppBarScrollBehavior::publish);
        connect(state, &AppBarScrollState::overlapChanged, this, &AppBarScrollBehavior::publish);
        connect(state, &QObject::destroyed, this, [this] {
            m_state.set(this, nullptr);
            attach();
            emit barStateChanged();
        });
    }
    attach();
    emit barStateChanged();
}

void AppBarScrollBehavior::publish()
{
    if (m_lastOffset != offset()) {
        m_lastOffset = offset();
        emit offsetChanged();
    }
    if (m_lastScrolled != scrolled()) {
        m_lastScrolled = scrolled();
        emit scrolledChanged();
    }
    if (m_lastDraggable != draggable()) {
        m_lastDraggable = draggable();
        emit draggableChanged();
    }
}

qreal AppBarScrollBehavior::distance() const
{
    const qreal top = m_view->property("topMargin").toReal();
    const qreal range = qMax<qreal>(0, m_view->property("contentHeight").toReal() + top
                                        + m_view->property("bottomMargin").toReal() - m_view->height());
    const qreal y = m_view->property("contentY").toReal() - m_view->property("originY").toReal() + top;
    return qBound<qreal>(0, m_reverse ? range - y : y, range);
}

void AppBarScrollBehavior::attach()
{
    stop();
    m_measured = m_ready && m_state && m_limit < 0;
    if (m_measured) {
        if (m_canScroll && m_view) {
            const qreal position = -distance();
            m_state->setScroll(m_limit, isPinned() ? std::nullopt : std::optional(position), position);
        } else {
            m_state->setLimit(m_limit);
        }
    }
    publish();
}

void AppBarScrollBehavior::setLimit(qreal value)
{
    if (m_limit == value)
        return;
    m_limit = value;
    if (!m_measured || !m_state || value >= 0) {
        attach();
    } else {
        // A change of constraints is not a new scroll. Keep partial reversals.
        const qreal fraction = m_state->fraction();
        const bool settling = m_snap.state() == QAbstractAnimation::Running;
        stop();
        auto *state = barState();
        state->setScroll(value, fraction * value, std::nullopt);
        if (settling && m_state == state && m_limit == value)
            _settle();
    }
    emit limitChanged();
}

void AppBarScrollBehavior::scroll()
{
    if (!m_measured || !m_state || !m_view || !m_canScroll)
        return;
    const qreal position = -distance();
    const qreal delta = position - m_state->contentOffset();
    if (delta == 0)
        return;
    stop();
    if (isPinned() || (position != 0 && delta > 0 && m_mode == ExitUntilCollapsed)) {
        m_state->setContentOffset(position);
        return;
    }
    m_state->setScroll(m_state->limit(), position == 0 ? 0 : m_state->position() + delta, position);
}

void AppBarScrollBehavior::stop() { m_snap.stop(); }

void AppBarScrollBehavior::_settle()
{
    if (!draggable() || !m_spec)
        return;
    stop();
    const qreal fraction = m_state->fraction();
    if (fraction < 0.01)
        m_state->setPosition(0);
    else if (fraction < 1)
        button::animate(m_snap, m_spec, offset(), fraction < 0.5 ? 0 : m_limit);
}

} // namespace md3e
