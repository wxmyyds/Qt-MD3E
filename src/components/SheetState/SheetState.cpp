#include "SheetState.h"

#include "Appearance.h"
#include "../Button/ButtonDrawing.h"

#include <QJSEngine>
#include <QQmlInfo>

namespace md3e {

using Value = SheetValue;

class SheetApproval final : public QObject {
    Q_OBJECT
  public:
    using QObject::QObject;
    Q_INVOKABLE bool acceptValue(int) const { return true; }
};

SheetState::SheetState(QObject *parent) : QObject(parent)
{
    connect(&m_motion, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) {
        if (m_position != v.toReal()) {
            m_position = v.toReal();
            emit frameChanged();
        }
    });
    connect(&m_motion, &QAbstractAnimation::stateChanged, this, &SheetState::isAnimationRunningChanged);
    connect(&m_motion, &QAbstractAnimation::finished, this, &SheetState::finish);
}

void SheetState::componentComplete() { initialize(); }

void SheetState::setInitialValue(int value)
{
    if (m_initial == value) return;
    m_initial = value;
    emit initialValueChanged();
}

void SheetState::setEnabledValues(const QVariantList &values)
{
    if (m_enabled == values) return;
    const bool wasPartial = hasPartiallyExpandedState();
    m_enabled = values;
    emit enabledValuesChanged();
    notifyAnchors(hasExpandedState(), wasPartial);
    reanchor();
}

QJSValue SheetState::confirmValueChange() const
{
    if (!m_confirm.isUndefined())
        return m_confirm;
    if (auto *engine = qjsEngine(this); engine && !m_accept.isCallable()) {
        auto receiver = engine->newQObject(new SheetApproval(const_cast<SheetState *>(this)));
        const auto method = receiver.property(QStringLiteral("acceptValue"));
        m_accept = method.property(QStringLiteral("bind")).callWithInstance(method, {receiver});
    }
    return m_accept;
}

void SheetState::setConfirmValueChange(const QJSValue &callback)
{
    if (m_confirm.strictlyEquals(callback)) return;
    m_confirm = callback;
    emit confirmValueChangeChanged();
}

void SheetState::fail(const QString &message) const
{
    if (auto *engine = qjsEngine(this))
        engine->throwError(message);
    else
        qWarning().noquote() << message;
}

bool SheetState::initialize()
{
    if (m_ready) return true;
    if (m_horizontal && m_initial == Value::PartiallyExpanded) {
        fail(QStringLiteral("Side sheets do not support PartiallyExpanded"));
        return false;
    }
    if (!m_enabled.contains(int(Value::Expanded)) || !m_enabled.contains(m_initial)) {
        fail(QStringLiteral("enabledValues must include Expanded and initialValue"));
        return false;
    }
    m_ready = true;
    setTarget(m_initial);
    finish();
    return true;
}

bool SheetState::allowsPartial() const
{
    return !m_horizontal && m_enabled.contains(int(Value::PartiallyExpanded));
}

void SheetState::notifyAnchors(bool expanded, bool partial)
{
    if (expanded != hasExpandedState()) emit hasExpandedStateChanged();
    if (partial != hasPartiallyExpandedState()) emit hasPartiallyExpandedStateChanged();
}

void SheetState::attach(QObject *host, bool horizontal)
{
    if (m_host == host && horizontal == m_horizontal) return;
    if (m_host) detach(m_host);
    initialize();
    m_horizontal = horizontal;
    m_host = host;
    if (m_horizontal && m_target == Value::PartiallyExpanded)
        qmlWarning(this) << "Side sheets do not support PartiallyExpanded";
}

void SheetState::detach(QObject *host)
{
    if (host != m_host) return;
    const bool expanded = hasExpandedState(), partial = hasPartiallyExpandedState();
    m_motion.stop();
    m_host.clear();
    m_horizontal = false;
    m_max = m_span = 0;
    if (m_dragging)
        setTarget(m_origin);
    m_dragging = m_dismiss = false;
    finish();
    notifyAnchors(expanded, partial);
}

void SheetState::measure(qreal span, qreal maximum)
{
    if (span == m_span && maximum == m_max) return;
    const bool expanded = hasExpandedState(), partial = hasPartiallyExpandedState();
    m_span = span;
    m_max = qMax<qreal>(0, maximum);
    notifyAnchors(expanded, partial);
    reanchor();
}

void SheetState::reanchor()
{
    if (!m_ready || !m_host || m_dragging) return;
    if (!m_enabled.contains(m_target))
        move(Value::Expanded, false, true);
    else if (isAnimationRunning()) {
        if (m_motion.endValue().toReal() != anchor(m_target))
            move(m_target, m_dismiss, m_target != Value::Hidden);
    } else {
        m_position = anchor(m_current);
        emit frameChanged();
    }
}

qreal SheetState::requireOffset() const
{
    if (!m_host || m_span <= 0) {
        fail(QStringLiteral("SheetState has not been laid out"));
        return qQNaN();
    }
    return m_span - extent();
}

bool SheetState::present() const
{
    if (m_horizontal && m_target == Value::PartiallyExpanded) return false;
    return m_target != Value::Hidden || isVisible() || m_dragging || m_position > 0;
}

qreal SheetState::anchor(int value) const
{
    if (value == Value::Expanded) return m_max;
    if (value == Value::PartiallyExpanded) return partial();
    return 0;
}

void SheetState::setTarget(int value)
{
    if (m_target != value) {
        m_target = value;
        emit targetValueChanged();
    }
}

void SheetState::finish()
{
    const bool notify = m_dismiss && m_target == Value::Hidden;
    const bool visible = isVisible();
    m_dismiss = false;
    m_position = anchor(m_target);
    if (m_current != m_target) {
        m_current = m_target;
        emit currentValueChanged();
        if (visible != isVisible()) emit isVisibleChanged();
    }
    emit frameChanged();
    if (notify && m_target == Value::Hidden) emit dismissed();
}

void SheetState::move(int value, bool user, bool spatial)
{
    m_motion.stop();
    m_dragging = false;
    m_dismiss = user && value == Value::Hidden;
    setTarget(value);
    if (value != m_target) return;
    const qreal end = anchor(value);
    if (m_position == end || !hasExpandedState()) {
        finish();
        return;
    }
    auto *theme = Appearance::instance();
    auto *spec = m_horizontal ? theme->sideSheet() : theme->bottomSheet();
    auto *motion = spec->property(spatial ? "showMotion" : "hideMotion").value<QObject *>();
    button::animate(m_motion, motion, m_position, end);
    emit frameChanged();
}

void SheetState::request(int value, bool user, bool spatial)
{
    if (!initialize()) return;
    if (!m_enabled.contains(value) || (value == Value::PartiallyExpanded && !allowsPartial())) {
        if (!user) fail(QStringLiteral("SheetValue is not enabled"));
        return;
    }
    if (!m_dragging && m_target == value) return;
    if ((!m_dragging || value != m_origin) && !m_confirm.isUndefined()) {
        const QPointer<SheetState> guard(this);
        const int previousTarget = m_target;
        const auto result = m_confirm.call({value});
        if (!guard || m_target != previousTarget) return;
        if (result.isError() || !result.toBool()) {
            cancelDrag();
            if (result.isError()) fail(result.toString());
            return;
        }
        // The callback may have changed the allowed anchors synchronously.
        if (!m_enabled.contains(value) || (value == Value::PartiallyExpanded && !allowsPartial())) {
            cancelDrag();
            return;
        }
    }
    move(value, user, m_dragging || spatial);
}

void SheetState::show() { request(allowsPartial() ? Value::PartiallyExpanded : Value::Expanded, false, true); }
void SheetState::expand() { request(Value::Expanded, false, true); }
void SheetState::partialExpand() { request(Value::PartiallyExpanded, false, false); }
void SheetState::hide() { request(Value::Hidden, false, false); }
void SheetState::dismiss() { request(Value::Hidden, true, false); }
void SheetState::back()
{
    request(distinct() && m_target == Value::Expanded ? Value::PartiallyExpanded : Value::Hidden, true, false);
}

void SheetState::toggle()
{
    if (distinct() && m_target == Value::PartiallyExpanded) expand();
    else if (m_enabled.contains(int(Value::Hidden))) dismiss();
    else if (distinct()) partialExpand();
}

void SheetState::beginDrag()
{
    // During an entry animation currentValue is still Hidden. A veto must
    // return to the already approved opening anchor, not silently close it.
    m_origin = m_current == Value::Hidden ? m_target : m_current;
    m_motion.stop();
    m_dismiss = false;
    m_dragging = true;
    m_position = extent();
    emit frameChanged();
}

int SheetState::candidate(qreal velocity) const
{
    const bool hidden = m_enabled.contains(int(Value::Hidden));
    const int low = distinct() && (!hidden || extent() > partial()) ? Value::PartiallyExpanded : Value::Hidden;
    const int high = distinct() && low == Value::Hidden ? Value::PartiallyExpanded : Value::Expanded;
    if (!hidden && !distinct()) return Value::Expanded;
    const qreal from = anchor(low), to = anchor(high);
    if (extent() <= from) return low;
    if (extent() >= to) return high;
    const auto *spec = Appearance::instance()->bottomSheet();
    if (qAbs(velocity) >= spec->property("velocityThreshold").toReal()) return velocity > 0 ? high : low;
    const qreal threshold = qMin(spec->property("positionalThreshold").toReal(), (to - from) / 2);
    const qreal pivot = anchor(m_origin) <= from ? from + threshold : to - threshold;
    return extent() >= pivot ? high : low;
}

void SheetState::dragTo(qreal value)
{
    if (!m_dragging) return;
    const qreal low = m_enabled.contains(int(Value::Hidden)) ? 0 : hasPartiallyExpandedState() ? partial() : m_max;
    m_position = qBound(low, value, m_max);
    setTarget(candidate(0));
    emit frameChanged();
}

void SheetState::cancelDrag()
{
    if (m_dragging) move(m_enabled.contains(m_origin) ? m_origin : Value::Expanded, false, true);
}

void SheetState::settle(qreal velocity)
{
    if (m_dragging) request(candidate(velocity), true, true);
}

} // namespace md3e

#include "SheetState.moc"
