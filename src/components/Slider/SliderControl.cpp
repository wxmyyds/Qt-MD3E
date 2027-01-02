#include "SliderControl.h"

#include "SliderFocus.h"
#include "SliderGeometry.h"
#include "../Badge/ComponentSlot.h"
#include "../SliderDefaults/SliderThumb.h"
#include "../SliderDefaults/SliderTrack.h"
#include "../SliderDefaults/SliderValueIndicator.h"

#include <QCursor>
#include <QGuiApplication>
#include <QHoverEvent>
#include <QQmlContext>
#include <QQmlInfo>
#include <QQmlProperty>
#include <QScopedValueRollback>

namespace md3e {

class SliderContent : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(QQuickItem *item READ item NOTIFY itemChanged)
  public:
    using QQuickItem::QQuickItem;
    QQuickItem *item() const { return m_item; }
    void setItem(QQuickItem *item)
    {
        if (m_item != item) {
            m_item = item;
            emit itemChanged();
        }
    }
  signals:
    void itemChanged();
  private:
    QPointer<QQuickItem> m_item;
};

class SliderSlot : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(QQuickItem *item READ item NOTIFY itemChanged)
  public:
    SliderSlot(QQuickItem *parent, const QString &name, const QString &loader)
        : QQuickItem(parent), m_loader(new SliderContent(this)), m_custom(new ComponentSlot(m_loader))
    {
        setObjectName(name);
        m_loader->setObjectName(loader);
        connect(this, &SliderSlot::itemChanged, this, [this] { m_loader->setItem(item()); });
        connect(m_custom, &ComponentSlot::itemChanged, this, &SliderSlot::itemChanged);
    }
    QQuickItem *item() const { return m_default ? m_default : m_custom->item(); }
    void install(QQmlComponent *component, QQuickItem *standard)
    {
        delete m_default;
        m_default = standard;
        if (standard)
            standard->setParentItem(m_loader);
        m_custom->setSource(component);
        emit itemChanged();
    }
    void place(const QRectF &rect)
    {
        setPosition(rect.topLeft());
        setSize(rect.size());
        m_loader->setSize(size());
        m_custom->fit(size());
        if (m_default)
            m_default->setSize(size());
    }
  signals:
    void itemChanged();
  private:
    SliderContent *const m_loader;
    ComponentSlot *const m_custom;
    QQuickItem *m_default = nullptr;
};

static constexpr const char *interactionNames[] = {"hovered", "focused", "pressed"};

SliderControl::SliderControl(Kind kind, QQuickItem *parent)
    : SliderPart(parent), m_range(kind == Range), m_vertical(kind == Vertical),
      m_rtl(QGuiApplication::isRightToLeft())
{
    setFlag(ItemIsFocusScope);
    m_track = new SliderSlot(this, m_range ? QStringLiteral("rangeTrackSlot") : QStringLiteral("sliderTrackSlot"),
                             m_range ? QStringLiteral("rangeTrackLoader") : QStringLiteral("sliderTrackLoader"));
    m_indicator = new SliderValueIndicator(this);
    setAcceptHoverEvents(true);
    setAcceptedMouseButtons(Qt::LeftButton);
    setKeepMouseGrab(true);
    setCursor(Qt::PointingHandCursor);
    m_indicator->setObjectName(m_range ? QStringLiteral("rangeValueIndicator") : QStringLiteral("sliderValueIndicator"));
    m_indicator->setZ(10);
    for (int i = 0; i < count(); ++i) {
        auto &h = m_handles[i];
        h.focus = new SliderFocus(this);
        h.focus->setObjectName(!m_range ? QStringLiteral("sliderFocusHost") : i ? QStringLiteral("rangeEndThumb") : QStringLiteral("rangeStartThumb"));
        h.focus->setFocus(!i);
        const QString slot = !m_range ? QStringLiteral("sliderThumbSlot") : i ? QStringLiteral("rangeEndSlot") : QStringLiteral("rangeStartSlot");
        h.slot = new SliderSlot(this, slot, m_range ? QString() : QStringLiteral("sliderThumbLoader"));
        connect(h.focus, &SliderFocus::adjust, this, [this, i](qreal next) {
            applyValue(i, next);
            emit valueChangeFinished();
        });
        connect(h.focus, &SliderFocus::visualFocusChanged, this, &SliderControl::refresh);
        connect(h.focus, &QQuickItem::activeFocusChanged, this, &SliderControl::refresh);
        connect(h.slot, &SliderSlot::itemChanged, this, [this, i] {
            if (auto *item = m_handles[i].slot->item()) {
                connect(item, &QQuickItem::implicitWidthChanged, this, &SliderControl::layout, Qt::UniqueConnection);
                connect(item, &QQuickItem::implicitHeightChanged, this, &SliderControl::layout, Qt::UniqueConnection);
            }
            layout();
        });
    }
    connect(m_track, &SliderSlot::itemChanged, this, [this] {
        if (auto *track = qobject_cast<SliderTrack *>(m_track->item()))
            connect(track, &SliderTrack::cornerChanged, this, &SliderControl::layout, Qt::UniqueConnection);
        layout();
    });
    const auto availabilityChanged = [this] {
        setCursor(isEnabled() ? Qt::PointingHandCursor : Qt::ArrowCursor);
        if (!isVisible() && hasActiveFocus())
            setFocus(false);
        if (!isEnabled() || !isVisible()) {
            m_handles[0].hovered = m_handles[1].hovered = false;
            clearDrag();
        }
        refresh();
    };
    connect(this, &QQuickItem::enabledChanged, this, availabilityChanged);
    connect(this, &QQuickItem::visibleChanged, this, availabilityChanged);
    connect(this, &SliderPart::sliderSizeChanged, this, &SliderControl::refresh);
    connect(this, &SliderPart::colorsChanged, this, &SliderControl::refresh);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SliderControl::refresh);
    reloadTrack();
    for (int i = 0; i < count(); ++i)
        reloadThumb(i);
    refresh();
}

SliderControl::~SliderControl()
{
    disconnect(this, nullptr, this, nullptr);
    detachScale();
    for (int i = 0; i < count(); ++i) {
        disconnect(m_handles[i].focus, nullptr, this, nullptr);
        restore(m_handles[i]);
    }
}

void SliderControl::componentComplete()
{
    QQuickItem::componentComplete();
    for (int i = 0; i < count(); ++i)
        capture(m_handles[i]);
    auto *context = qmlContext(this);
    QQmlProperty::write(this, QStringLiteral("Accessible.ignored"), true, context);
    QQmlProperty(this, QStringLiteral("Accessible.name"), context).connectNotifySignal(this, SLOT(updateNames()));
    QQmlProperty(this, QStringLiteral("LayoutMirroring.enabled"), context).connectNotifySignal(this, SLOT(updateMirror()));
    for (int i = 0; i < count(); ++i) {
        m_handles[i].focus->installAccessibility(context);
        if (m_handles[i].component)
            reloadThumb(i);
    }
    if (m_trackSource)
        reloadTrack();
    updateNames();
    updateMirror();
    refresh();
}

void SliderControl::updateMirror()
{
    if (!qmlContext(this) || !qmlContext(this)->isValid()) return;
    const bool rtl = QQmlProperty::read(this, QStringLiteral("LayoutMirroring.enabled"), qmlContext(this)).toBool();
    if (m_rtl != rtl) {
        m_rtl = rtl;
        refresh();
    }
}

void SliderControl::updateNames()
{
    if (!qmlContext(this) || !qmlContext(this)->isValid()) return;
    const auto name = QQmlProperty::read(this, QStringLiteral("Accessible.name"), qmlContext(this)).toString();
    if (m_range) {
        const auto prefix = name.isEmpty() ? QStringLiteral("Range") : name;
        m_handles[0].focus->setName(prefix + QStringLiteral(" start"));
        m_handles[1].focus->setName(prefix + QStringLiteral(" end"));
    } else {
        m_handles[0].focus->setName(name);
    }
}

void SliderControl::detachScale()
{
    if (!m_scale)
        return;
    disconnect(m_scale, nullptr, this, nullptr);
    if (m_active >= 0)
        m_scale->setDragging(false);
    m_active = -1;
    m_overlap = false;
    if (auto *state = single()) {
        state->setVisualFocus(false);
    } else if (auto *state = range()) {
        state->setStartVisualFocus(false);
        state->setEndVisualFocus(false);
    }
}

void SliderControl::setScaleState(SliderScale *state)
{
    if (m_scale == state)
        return;
    detachScale();
    m_scale = state;
    if (state) {
        connect(state, &SliderScale::trackRangeChanged, this, &SliderControl::refresh);
        connect(state, &SliderScale::stepsChanged, this, &SliderControl::refresh);
        connect(state, &SliderScale::isDraggingChanged, this, &SliderControl::refresh);
        if (m_range) {
            connect(range(), &RangeSliderState::startValueChanged, this, &SliderControl::refresh);
            connect(range(), &RangeSliderState::endValueChanged, this, &SliderControl::refresh);
        } else {
            connect(single(), &SliderState::valueChanged, this, &SliderControl::refresh);
        }
        connect(state, &QObject::destroyed, this, [this] {
            m_active = -1;
            m_overlap = false;
            refresh();
            emit sliderStateChanged();
        });
    }
    refresh();
    emit sliderStateChanged();
}

void SliderControl::reloadTrack()
{
    m_standardTrack = m_trackSource ? nullptr : new SliderTrack(m_track);
    m_track->install(m_trackSource, m_standardTrack);
    refresh();
}

void SliderControl::setTrack(QQmlComponent *component)
{
    if (m_trackSource == component)
        return;
    disconnect(m_trackDestroyed);
    m_trackSource = component;
    if (component)
        m_trackDestroyed = connect(component, &QObject::destroyed, this, [this] { reloadTrack(); emit trackChanged(); });
    if (isComponentComplete())
        reloadTrack();
    emit trackChanged();
}

void SliderControl::reloadThumb(int index)
{
    auto &h = m_handles[index];
    h.standard = h.component ? nullptr : new SliderThumb(h.slot);
    h.slot->install(h.component, h.standard);
    refresh();
}

void SliderControl::setThumbComponent(int index, QQmlComponent *value)
{
    auto &h = m_handles[index];
    if (h.component == value)
        return;
    disconnect(h.componentDestroyed);
    h.component = value;
    if (value) {
        h.componentDestroyed = connect(value, &QObject::destroyed, this, [this, index] {
            reloadThumb(index);
            emit index ? lastThumbChanged() : firstThumbChanged();
        });
    }
    if (isComponentComplete())
        reloadThumb(index);
    emit index ? lastThumbChanged() : firstThumbChanged();
}

void SliderControl::capture(Handle &handle)
{
    if (!handle.source)
        return;
    for (int i = 0; i < 3; ++i)
        handle.previous[i] = handle.source->property(interactionNames[i]);
}

void SliderControl::restore(Handle &handle)
{
    if (!handle.source)
        return;
    disconnect(handle.sourceDestroyed);
    const auto source = handle.source;
    handle.source = nullptr;
    const auto previous = handle.previous;
    for (int i = 0; source && i < 3; ++i) {
        if (previous[i].isValid())
            source->setProperty(interactionNames[i], previous[i]);
    }
}

void SliderControl::setInteraction(int index, QObject *source)
{
    auto &h = m_handles[index];
    if (h.source == source)
        return;
    restore(h);
    h.source = source;
    if (source) {
        if (isComponentComplete())
            capture(h);
        h.sourceDestroyed = connect(source, &QObject::destroyed, this, [this, index] {
            emit index ? lastSourceChanged() : firstSourceChanged();
        });
    }
    refresh();
    emit index ? lastSourceChanged() : firstSourceChanged();
}

void SliderControl::setShowValueIndicator(bool value)
{
    if (m_showIndicator == value)
        return;
    m_showIndicator = value;
    updateIndicator();
    emit showValueIndicatorChanged();
}

void SliderControl::setValueFormatter(const QJSValue &value)
{
    if (m_formatter.strictlyEquals(value))
        return;
    m_formatter = value;
    updateIndicator();
    emit valueFormatterChanged();
}

void SliderControl::setVertical(bool value)
{
    if (m_vertical == value)
        return;
    m_vertical = value;
    refresh();
    emit directionChanged();
}

void SliderControl::setTopToBottom(bool value)
{
    if (m_topToBottom == value)
        return;
    m_topToBottom = value;
    refresh();
    emit directionChanged();
}

qreal SliderControl::current(int index) const
{
    if (!m_scale)
        return 0;
    if (m_range)
        return index ? range()->endValue() : range()->startValue();
    return single()->value();
}

void SliderControl::applyValue(int index, qreal value)
{
    if (!m_scale)
        return;
    auto *state = m_scale.data();
    const qreal previous = current(index);
    if (m_range) {
        if (index)
            range()->setEndValue(value);
        else
            range()->setStartValue(value);
    } else {
        single()->setValue(value);
    }
    if (m_scale == state && current(index) != previous)
        notifyValue();
}

void SliderControl::refresh()
{
    if (m_standardTrack) {
        m_standardTrack->setSliderState(single());
        m_standardTrack->setRangeSliderState(range());
        m_standardTrack->setColors(colors());
        m_standardTrack->setSliderSize(sliderSize());
    }
    for (int i = 0; i < count(); ++i) {
        auto &h = m_handles[i];
        const bool pressed = m_active == i || (single() && single()->isDragging());
        const bool focused = h.focus->hasActiveFocus();
        if (h.standard) {
            h.standard->setColors(colors());
            h.standard->setSliderSize(sliderSize());
            h.standard->setVertical(m_vertical);
            h.standard->setPressed(pressed);
            h.standard->setVisualFocus(isEnabled() && h.focus->visualFocus());
            h.standard->setFocused(focused);
            h.standard->setHovered(h.hovered);
        }
        if (h.source && isComponentComplete()) {
            // A notify handler can detach or replace the source synchronously.
            const auto source = h.source;
            const bool flags[] = {h.hovered, focused, pressed};
            for (int j = 0; j < 3 && source && source == h.source; ++j) {
                const bool next = isVisible() && isEnabled() && flags[j];
                if (h.previous[j].isValid() && h.source->property(interactionNames[j]).toBool() != next)
                    h.source->setProperty(interactionNames[j], next);
            }
        }
    }
    // Publish focus outside the layout guard. Its notify handlers may move
    // focus again, and that nested refresh must clear the old focus state.
    const auto visualFocus = [this](int index) {
        return isVisible() && isEnabled() && m_handles[index].focus->visualFocus();
    };
    if (auto *state = single()) {
        state->setVisualFocus(visualFocus(0));
    } else if (auto *state = range()) {
        state->setStartVisualFocus(visualFocus(0));
        if (state == range())
            state->setEndVisualFocus(visualFocus(1));
    }
    layout();
}

void SliderControl::layout()
{
    if (m_layoutActive || !isComponentComplete())
        return;
    QScopedValueRollback<bool> guard(m_layoutActive, true);
    const qreal thickness = slider::metric("slider.trackHeights", sliderSize());
    const qreal handle = slider::metric("slider.handleHeights", sliderSize());
    const qreal span = Appearance::token("slider.handleWidth").toReal();
    const qreal minimum = Appearance::token("slider.minimumTarget").toReal();
    const qreal cross = qMax(minimum, qMax(thickness, handle));
    const qreal length = Appearance::token("slider.defaultLength").toReal();
    setImplicitSize(m_vertical ? cross : length, m_vertical ? length : cross);
    if (auto *context = qmlContext(this); context && context->isValid()) {
        QQmlProperty::write(this, QStringLiteral("Layout.minimumWidth"), m_vertical ? cross : minimum * count(), context);
        QQmlProperty::write(this, QStringLiteral("Layout.minimumHeight"), m_vertical ? minimum : cross, context);
    }
    QSizeF size[2];
    for (int i = 0; i < count(); ++i) {
        const auto *item = m_handles[i].slot->item();
        size[i] = item ? QSizeF(item->implicitWidth(), item->implicitHeight())
                       : m_vertical ? QSizeF(handle, span) : QSizeF(span, handle);
    }
    const qreal left = size[m_range && m_rtl ? 1 : 0].width() / 2;
    const qreal right = size[m_range && !m_rtl ? 1 : 0].width() / 2;
    const qreal axis = qMax(0., m_vertical ? height() - size[0].height() : width() - left - right);
    m_track->place(m_vertical ? QRectF((width() - thickness) / 2, size[0].height() / 2, thickness, axis)
                              : QRectF(left, (height() - thickness) / 2, axis, thickness));
    auto *track = qobject_cast<SliderTrack *>(m_track->item());
    m_corner = track ? track->corner() : qMin(thickness / 2, slider::metric("slider.trackCorners", sliderSize()));
    // Each setter can synchronously detach the state through a QML binding.
    auto *scale = m_scale.data();
    if (scale)
        scale->setRtl(m_rtl);
    if (auto *state = single()) {
        state->setVertical(m_vertical);
        if (state == single()) state->setReverseVertical(!m_topToBottom);
        if (state == single()) state->setThumbWidth(size[0].width());
        if (state == single()) state->setThumbHeight(size[0].height());
    } else if (auto *state = range()) {
        state->setStartThumbWidth(size[0].width());
        if (state == range()) state->setEndThumbWidth(size[1].width());
    }
    if (m_scale != scale) {
        m_layoutActive = false;
        layout();
        return;
    }
    const auto bounds = m_scale ? m_scale->trackRange() : QPointF();
    bool moved = false;
    for (int i = 0; i < count(); ++i) {
        auto &h = m_handles[i];
        const qreal fraction = m_scale ? m_scale->_fraction(current(i)) : i;
        const qreal logical = slider::position(axis, m_corner, m_scale && m_scale->steps(), fraction);
        const qreal pos = reversed() ? axis - logical : logical;
        moved |= pos != h.position;
        h.position = pos;
        const QPointF center(m_vertical ? width() / 2 : left + pos, m_vertical ? m_track->y() + pos : height() / 2);
        h.slot->place({center - QPointF(size[i].width() / 2, size[i].height() / 2), size[i]});
        h.slot->setZ(m_active == i ? 3 : 2);
        const QSizeF target = m_range ? QSizeF(qMax(minimum, size[i].width()), cross) : this->size();
        h.focus->setSize(target);
        h.focus->setPosition(m_range ? center - QPointF(target.width() / 2, target.height() / 2) : QPointF());
        h.focus->setBounds(m_scale, current(i), i ? current(0) : bounds.x(),
                           m_range && !i ? current(1) : bounds.y(), m_vertical, reversed());
    }
    if (moved)
        emit positionsChanged();
    updateIndicator();
}

void SliderControl::updateIndicator()
{
    int active = m_active;
    if (!m_range && m_scale && m_scale->isDragging())
        active = 0;
    for (int i = 0; active < 0 && i < count(); ++i) {
        if (m_handles[i].focus->visualFocus())
            active = i;
    }
    if (!m_scale || !m_showIndicator || !isVisible() || !isEnabled()) {
        m_indicator->setShown(false);
        return;
    }
    const bool shown = active >= 0;
    if (shown)
        m_label = active;
    QString text;
    const qreal value = current(m_label);
    if (m_formatter.isCallable()) {
        const QJSValue result = m_formatter.call({value});
        if (result.isError())
            qmlWarning(this) << result.toString();
        else
            text = result.toString();
    } else {
        text = slider::formatValue(value, m_scale->steps());
    }
    m_indicator->setText(text);
    auto *slot = m_handles[m_label].slot;
    m_indicator->setPosition({slot->x() + (slot->width() - m_indicator->width()) / 2,
                              slot->y() - m_indicator->height() - Appearance::token("slider.valueIndicatorGap").toReal()});
    m_indicator->setShown(shown);
}

void SliderControl::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size())
        layout();
}

void SliderControl::updateHover(const QPointF &point)
{
    if (!isEnabled() || m_active >= 0)
        return;
    const qreal x = point.x() - m_track->x();
    const bool first = !m_range || qAbs(x - m_handles[0].position) <= qAbs(x - m_handles[1].position);
    if (m_handles[0].hovered == first && m_handles[1].hovered == !first)
        return;
    m_handles[0].hovered = first;
    m_handles[1].hovered = !first;
    refresh();
}

void SliderControl::hoverEnterEvent(QHoverEvent *event) { updateHover(event->position()); }
void SliderControl::hoverMoveEvent(QHoverEvent *event) { updateHover(event->position()); }
void SliderControl::hoverLeaveEvent(QHoverEvent *)
{
    m_handles[0].hovered = m_handles[1].hovered = false;
    refresh();
}

void SliderControl::select(int index)
{
    m_active = index;
    m_handles[index].focus->takePointerFocus();
    refresh();
}

void SliderControl::mousePressEvent(QMouseEvent *event)
{
    if (!isEnabled() || !m_scale) {
        event->ignore();
        return;
    }
    event->accept();
    m_lastPointer = event->position();
    m_pressX = m_lastPointer.x() - m_track->x();
    const qreal first = m_handles[0].position, last = m_handles[1].position;
    const bool same = m_range && first == last;
    m_overlap = same && qAbs(first - m_pressX) <= m_handles[0].slot->width() / 2;
    const bool start = same ? (m_rtl ? m_pressX > first : m_pressX < first) : qAbs(first - m_pressX) <= qAbs(last - m_pressX);
    select(!m_range || start ? 0 : 1);
    if (m_active >= 0 && m_scale)
        m_scale->setDragging(true);
    if (!m_overlap)
        movePointer(event->position());
}

void SliderControl::movePointer(const QPointF &point)
{
    if (m_active < 0 || !m_scale)
        return;
    m_lastPointer = point;
    const qreal pos = m_vertical ? point.y() - m_track->y() : point.x() - m_track->x();
    if (m_overlap) {
        if (qAbs(pos - m_pressX) < 1)
            return;
        m_overlap = false;
        select((m_rtl ? pos > m_pressX : pos < m_pressX) ? 0 : 1);
        if (m_active < 0 || !m_scale)
            return;
    }
    const qreal length = m_vertical ? m_track->height() : m_track->width();
    applyValue(m_active, slider::valueAt(*m_scale, reversed() ? length - pos : pos, length, m_corner));
}

void SliderControl::mouseMoveEvent(QMouseEvent *event) { movePointer(event->position()); }
void SliderControl::mouseUngrabEvent() { clearDrag(); }
void SliderControl::mouseReleaseEvent(QMouseEvent *event)
{
    if (event->button() != Qt::LeftButton)
        return;
    if (event->position() != m_lastPointer)
        movePointer(event->position());
    if (m_active < 0)
        return;
    clearDrag();
    emit valueChangeFinished();
}

void SliderControl::clearDrag()
{
    if (m_active < 0)
        return;
    m_active = -1;
    m_overlap = false;
    if (m_scale)
        m_scale->setDragging(false);
    refresh();
}

} // namespace md3e

#include "SliderControl.moc"
