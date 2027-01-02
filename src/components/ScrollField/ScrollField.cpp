#include "ScrollField.h"
#include "../Checkbox/InkDrawing.h"
#include "../RippleEffect/RippleEffect.h"
#include "../ScrollFieldDefaults/ScrollFieldItem.h"
#include "../StateLayer/StateLayer.h"
#include "../TooltipBox/MessageItems.h"

#include <QAccessible>
#include <QFontMetricsF>
#include <QGuiApplication>
#include <QHoverEvent>
#include <QQmlContext>
#include <QQmlInfo>
#include <QScopedValueRollback>
#include <QStyleHints>
#include <cmath>

namespace md3e {

// Quick can reject a pointer outside the item bounds before calling contains().
// The touch target therefore has its own geometry, independent of the clipped viewport.
class WheelInput final : public QQuickItem {
  public:
    explicit WheelInput(ScrollField *host) : QQuickItem(host), m_host(host)
    {
        setAcceptedMouseButtons(Qt::LeftButton);
        setKeepMouseGrab(true);
    }
  protected:
    void mousePressEvent(QMouseEvent *event) override
    {
        if (!m_host->state() || !m_host->state()->itemCount()) { event->ignore(); return; }
        m_host->press(event->position() + position());
    }
    void mouseMoveEvent(QMouseEvent *event) override { m_host->move(event->position().y() + y()); }
    void mouseReleaseEvent(QMouseEvent *event) override { m_host->release(event->position().y() + y()); }
    void mouseUngrabEvent() override { m_host->cancel(); }
    void wheelEvent(QWheelEvent *event) override { m_host->wheel(event); }
  private:
    ScrollField *const m_host;
};

class WheelSlot final : public QQuickItem {
  public:
    explicit WheelSlot(QQuickItem *parent) : QQuickItem(parent) {}
    void configure(ScrollField *host, int index, bool selected)
    {
        if (!m_item) {
            if (auto *field = host->field()) {
                if (!field->isReady()) return;
                auto *context = field->creationContext();
                auto *object = field->beginCreate(context ? context : field->engine()->rootContext());
                if (!object) return;
                object->setParent(this);
                m_item = qobject_cast<QQuickItem *>(object);
                if (m_item) {
                    m_item->setParentItem(this);
                    field->setInitialProperties(object, {{"index", index}, {"selected", selected}});
                }
                field->completeCreate();
                if (host->m_resetPending) return;
                if (!m_item || field->isError()) {
                    qmlWarning(host) << "Invalid ScrollField delegate" << field->errorString();
                    object->deleteLater();
                    m_item.clear();
                    return;
                }
            } else {
                auto *label = new ScrollFieldItem(this);
                label->setIndex(index);
                label->setSelected(selected);
                label->setColors(host->colors());
                m_item = label;
                m_label = label;
            }
            message::attached(m_item, "Accessible.ignored", true, host);
            connect(m_item, &QQuickItem::widthChanged, this, &WheelSlot::center);
            connect(m_item, &QQuickItem::heightChanged, this, &WheelSlot::center);
        }
        if (auto *label = m_label.data()) {
            if (label->index() != index + host->m_numberOffset || label->objectName().isEmpty())
                label->setObjectName(QStringLiteral("scrollValue-%1").arg(index));
            label->setLocale(host->locale());
            label->setColors(host->colors());
            label->setIndex(index + host->m_numberOffset);
            label->setSelected(selected);
        } else {
            m_item->setProperty("index", index);
            m_item->setProperty("selected", selected);
        }
        center();
    }
  private:
    void center()
    {
        if (m_item) m_item->setPosition({(width() - m_item->width()) / 2, (height() - m_item->height()) / 2});
    }
    QPointer<QQuickItem> m_item;
    QPointer<ScrollFieldItem> m_label;
};

ScrollField::ScrollField(QQuickItem *parent)
    : QQuickItem(parent), m_background(new InkRect(this, QStringLiteral("scrollBackground"))),
      m_layer(new StateLayer(m_background)), m_ripple(new RippleEffect(m_background)),
      m_ring(new InkRect(m_background, QStringLiteral("scrollFocus"))), m_view(new QQuickItem(this)), m_input(new WheelInput(this))
{
    m_view->setClip(true);
    setFocusPolicy(Qt::StrongFocus);
    setAcceptHoverEvents(true);
    connect(this, &QQuickItem::enabledChanged, this, [this] {
        if (!isEnabled()) {
            m_remainder = 0;
            cancel();
        }
        feedback();
    });
    connect(this, &QQuickItem::activeFocusChanged, this, &ScrollField::feedback);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ScrollField::refresh);
    setColors(new ScrollFieldColors(this));
    refresh();
}

ScrollField::~ScrollField()
{
    // Detaching a focused item emits activeFocusChanged from ~QQuickItem.
    disconnect(this, nullptr, this, nullptr);
    detachSource();
}

void ScrollField::componentComplete()
{
    QQuickItem::componentComplete();
    auto *context = qmlContext(this);
    if (context && context->isValid()) {
        QQmlProperty role(this, QStringLiteral("Accessible.role"), context);
        if (role.write(int(QAccessible::SpinBox))) {
            m_accessible = role.object();
            connect(m_accessible, SIGNAL(increaseAction()), this, SLOT(increase()));
            connect(m_accessible, SIGNAL(decreaseAction()), this, SLOT(decrease()));
            connect(m_accessible, SIGNAL(pressAction()), this, SLOT(activate()));
        }
    }
    refresh();
}

void ScrollField::setState(ScrollFieldState *state)
{
    if (m_state == state) return;
    cancel();
    m_remainder = 0;
    if (m_state) disconnect(m_state, nullptr, this, nullptr);
    m_state = state;
    if (state) {
        connect(state, &ScrollFieldState::itemCountChanged, this, &ScrollField::refresh);
        connect(state, &ScrollFieldState::positionChanged, this, &ScrollField::updateFields);
        connect(state, &ScrollFieldState::targetOptionChanged, this, &ScrollField::updateAccessibility);
        connect(state, &QObject::destroyed, this, [this] { cancel(); refresh(); emit stateChanged(); });
    }
    refresh();
    emit stateChanged();
}

void ScrollField::setContentDescription(const QVariant &value)
{
    if (value.value<QObject *>() || m_description == value) return;
    m_description = value;
    updateAccessibility();
    emit contentDescriptionChanged();
}

void ScrollField::setFieldAccessibilityDescription(const QJSValue &value)
{
    if (m_formatter.strictlyEquals(value)) return;
    m_formatter = value;
    updateAccessibility();
    emit fieldAccessibilityDescriptionChanged();
}

void ScrollField::setNumberOffset(int offset)
{
    if (m_numberOffset == offset) return;
    m_numberOffset = offset;
    updateFields();
    updateAccessibility();
}

void ScrollField::updateAccessibility()
{
    if (!m_accessible) return;
    m_accessible->setProperty("name", m_description.toString());
    const int option = m_state ? m_state->targetOption() : -1;
    QString description;
    if (option >= 0) {
        description = m_formatter.isCallable() ? m_formatter.call({option}).toString()
                                               : ScrollFieldItem::digits(m_locale, option + m_numberOffset, 1);
    }
    if (m_accessible) m_accessible->setProperty("description", description);
}

void ScrollField::increase() { if (isEnabled() && m_state) m_state->_step(1); }
void ScrollField::decrease() { if (isEnabled() && m_state) m_state->_step(-1); }
void ScrollField::activate() { if (isEnabled()) forceActiveFocus(Qt::TabFocusReason); }

void ScrollField::setShape(qreal value)
{
    if (!m_shape.assign(value)) return;
    layout();
    emit shapeChanged();
}

void ScrollField::setColors(ScrollFieldColors *colors)
{
    if (m_colors == colors) return;
    if (m_colors) disconnect(m_colors, nullptr, this, nullptr);
    m_colors.set(this, colors);
    if (colors) {
        connect(colors, &ScrollFieldColors::containerColorChanged, this, &ScrollField::feedback);
        connect(colors, &ScrollFieldColors::disabledContainerColorChanged, this, &ScrollField::feedback);
    }
    feedback();
    updateFields();
    emit colorsChanged();
}

void ScrollField::setInteractionSource(QObject *source)
{
    if (m_source == source) return;
    detachSource();
    m_source = source;
    updateSource();
    emit interactionSourceChanged();
}

void ScrollField::detachSource()
{
    const auto source = m_source;
    m_source.clear();
    for (auto *key : {"hovered", "focused", "pressed"}) {
        if (!source || source == m_source) break;
        source->setProperty(key, false);
    }
}

void ScrollField::updateSource()
{
    const auto source = m_source;
    if (!source) return;
    source->setProperty("hovered", isEnabled() && m_hover);
    if (source && source == m_source) source->setProperty("focused", m_visual);
    if (source && source == m_source) source->setProperty("pressed", isEnabled() && m_pressed);
}

void ScrollField::setField(QQmlComponent *field)
{
    if (m_field == field) return;
    if (m_field) disconnect(m_field, nullptr, this, nullptr);
    m_field = field;
    if (field) {
        connect(field, &QQmlComponent::statusChanged, this, &ScrollField::updateFields);
        connect(field, &QObject::destroyed, this, [this] { m_resetPending = true; updateFields(); emit fieldChanged(); });
    }
    m_resetPending = true;
    updateFields();
    emit fieldChanged();
}

void ScrollField::setLocale(const QLocale &locale)
{
    if (m_locale == locale) return;
    m_locale = locale;
    refresh();
    emit localeChanged();
}

QQuickItem *ScrollField::background() const { return m_background; }

void ScrollField::refresh()
{
    if (!isComponentComplete()) return;
    auto *spec = Appearance::instance()->scrollField();
    if (m_shape.followsTheme() && m_shape.update(spec->property("radius").toReal())) emit shapeChanged();
    const int count = m_state ? m_state->itemCount() : 0;
    const int tier = count <= 100 ? 0 : count <= 1000 ? 1 : 2;
    const qreal minimum = spec->property("minWidths").toList().value(tier).toReal();
    const qreal pad = spec->property("horizontalPadding").toList().value(tier).toReal();
    const auto text = ScrollFieldItem::digits(m_locale, qMax(0, count - 1), 2);
    const auto advance = QFontMetricsF(ScrollFieldItem::numberFont(1)).horizontalAdvance(text);
    m_step = spec->property("itemHeight").toReal();
    setImplicitSize(qMax(minimum, qCeil(advance) + 2 * pad), spec->property("containerHeight").toReal());
    message::attached(this, "Layout.minimumWidth", minimum);
    message::attached(this, "Layout.minimumHeight", spec->property("minimumHeight"));
    if (m_state && m_empty != (count == 0)) {
        m_empty = !count;
        setVisible(!m_empty);
    }
    const auto ink = spec->property("interactionColor").value<QColor>();
    m_layer->setColor(ink);
    m_ripple->setColor(ink);
    layout();
    feedback();
    updateAccessibility();
}

void ScrollField::geometryChange(const QRectF &now, const QRectF &old)
{
    QQuickItem::geometryChange(now, old);
    if (now.size() != old.size()) layout();
}

void ScrollField::layout()
{
    m_background->setSize(size());
    m_background->setRadius(shape());
    m_view->setSize(size());
    const qreal hit = qMax(height(), 2 * message::metric("scrollField.minimumTarget") + m_step);
    m_input->setSize({width(), hit});
    m_input->setY((height() - hit) / 2);
    m_layer->setSize(size());
    m_layer->setLayerRadius(shape());
    m_ripple->setSize(size());
    m_ripple->setShapeRadius(shape());
    m_ring->focusFrame(m_background, message::metric("scrollField.focusOffset"), message::metric("scrollField.focusThickness"),
                       shape(), message::ink("scrollField.focusIndicatorColor"));
    updateFields();
}

void ScrollField::feedback()
{
    const bool focus = isEnabled() && hasActiveFocus() && (m_reason == Qt::TabFocusReason
        || m_reason == Qt::BacktabFocusReason || m_reason == Qt::ShortcutFocusReason);
    if (m_visual != focus) {
        m_visual = focus;
        emit visualFocusChanged();
    }
    if (m_colors) m_background->setColor(isEnabled() ? m_colors->containerColor() : m_colors->disabledContainerColor());
    m_ring->setVisible(focus);
    m_layer->setFocused(focus);
    m_layer->setHovered(m_hover);
    updateSource();
}

void ScrollField::resetPool()
{
    for (auto *slot : std::as_const(m_pool)) {
        slot->setParentItem(nullptr);
        slot->deleteLater();
    }
    m_pool.clear();
}

void ScrollField::updateFields()
{
    if (!isComponentComplete()) return;
    if (m_updating) {
        // A delegate can change the field or state while it is being created.
        polish();
        return;
    }
    QScopedValueRollback guard(m_updating, true);
    if (m_resetPending) {
        m_resetPending = false;
        resetPool();
    }
    if (!m_state || !m_state->itemCount() || m_step <= 0) {
        resetPool();
        return;
    }
    const int side = qCeil(height() / (2 * m_step)) + 1;
    const int count = 2 * side + 1;
    while (m_pool.size() < count) m_pool.append(new WheelSlot(m_view));
    while (m_pool.size() > count) delete m_pool.takeLast();
    const qreal position = m_state->position();
    const qint64 center = qint64(std::floor(position + .5)), first = center - side;
    for (int i = 0; i < count; ++i) {
        // Only recycle at a viewport edge. Visible pages retain their motion tracks.
        const qint64 page = first + ((i - first) % count + count) % count;
        if (m_resetPending || !m_state || !m_state->itemCount()) return;
        const int option = m_state->wrappedPage(page);
        auto *slot = m_pool.at(i);
        slot->setVisible(m_state->itemCount() > 1 || page == center);
        slot->setSize({width(), m_step});
        slot->setY((height() - m_step) / 2 + (page - position) * m_step);
        if (m_resetPending || !m_state) return;
        slot->configure(this, option, page == center);
    }
}

void ScrollField::press(QPointF point)
{
    forceActiveFocus(Qt::MouseFocusReason);
    setFocusReason(Qt::MouseFocusReason);
    if (!m_state) return;
    m_state->stopSnap();
    if (!m_state) return;
    m_origin = m_state->position();
    m_start = point.y();
    m_pressed = true;
    m_ripple->startAt(point.x(), qBound<qreal>(0, m_start, height()));
    updateSource();
}

void ScrollField::move(qreal y)
{
    if (!m_pressed || !m_state || m_state->itemCount() < 2 || m_step <= 0) return;
    const qreal delta = m_start - y;
    if (qAbs(delta) > QGuiApplication::styleHints()->startDragDistance()) m_state->setDragging(true);
    if (m_pressed && m_state && m_state->dragging()) m_state->setPosition(m_origin + delta / m_step);
}

void ScrollField::release(qreal y)
{
    if (!m_pressed) return;
    m_pressed = false;
    m_ripple->finish();
    updateSource();
    if (!m_state || m_step <= 0) return;
    const auto offset = m_state->dragging() || m_state->itemCount() < 2 ? 0 : (y - height() / 2) / m_step;
    m_state->settle(qint64(std::floor(m_state->position() + offset + .5)));
}

void ScrollField::cancel()
{
    if (!m_pressed) return;
    m_pressed = false;
    m_ripple->finish();
    if (m_state) m_state->scrollToOption(m_state->wrappedPage(qint64(std::floor(m_origin + .5))));
    updateSource();
}

void ScrollField::wheel(QWheelEvent *event)
{
    const auto pixels = event->pixelDelta().y();
    const auto angle = event->angleDelta().y();
    if (!m_state || (!pixels && !angle) || m_step <= 0) { event->ignore(); return; }
    const auto state = m_state;
    if (hasActiveFocus()) setFocusReason(Qt::MouseFocusReason);
    if (!state || state != m_state) return;
    m_remainder -= pixels ? pixels / m_step : angle / 120.;
    const int steps = int(std::trunc(m_remainder));
    m_remainder -= steps;
    if (steps) m_state->_step(steps);
    event->accept();
}

void ScrollField::keyPressEvent(QKeyEvent *event)
{
    switch (event->key()) {
    case Qt::Key_Up: decrease(); break;
    case Qt::Key_Down: increase(); break;
    case Qt::Key_Space: case Qt::Key_Return: case Qt::Key_Enter: break;
    default: event->ignore(); return;
    }
    setFocusReason(Qt::TabFocusReason);
    event->accept();
}

void ScrollField::setFocusReason(Qt::FocusReason reason)
{
    if (m_reason == reason) return;
    m_reason = reason;
    feedback();
    emit focusReasonChanged();
}

void ScrollField::focusInEvent(QFocusEvent *event) { QQuickItem::focusInEvent(event); setFocusReason(event->reason()); }
void ScrollField::focusOutEvent(QFocusEvent *event) { QQuickItem::focusOutEvent(event); setFocusReason(event->reason()); }
void ScrollField::hoverEnterEvent(QHoverEvent *event) { m_hover = true; feedback(); emit hoveredChanged(); event->ignore(); }
void ScrollField::hoverLeaveEvent(QHoverEvent *) { m_hover = false; feedback(); emit hoveredChanged(); }

} // namespace md3e
