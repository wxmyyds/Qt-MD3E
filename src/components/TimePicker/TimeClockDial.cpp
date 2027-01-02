#include "TimeClockDial.h"
#include "TimePeriodSelector.h"
#include "../TimePickerSelectionMode/TimePickerSelectionMode.h"
#include "../TooltipBox/MessageItems.h"

#include <QAccessible>
#include <QGuiApplication>
#include <QMouseEvent>
#include <QStyleHints>
#include <QtMath>
#include <cmath>

namespace md3e {
namespace {
QPointF radial(qreal degrees, qreal radius)
{
    const auto angle = qDegreesToRadians(degrees);
    return {std::sin(angle) * radius, -std::cos(angle) * radius};
}
}

TimeClockDial::TimeClockDial(QQuickItem *parent)
    : QQuickItem(parent), m_face(new InkRect(this, QStringLiteral("timeDialFace"))),
      m_hand(new QQuickItem(this)), m_track(new InkRect(m_hand, QStringLiteral("timeDialTrack"))),
      m_center(new InkRect(m_hand, QStringLiteral("timeDialCenter"))),
      m_handle(new InkRect(m_hand, QStringLiteral("timeDialHandle"))),
      m_dot(new InkRect(m_handle, QStringLiteral("timeDialDot")))
{
    setObjectName(QStringLiteral("timePickerDial"));
    setFocusPolicy(Qt::StrongFocus);
    setAcceptedMouseButtons(Qt::LeftButton);
    m_track->setSmooth(true);
    connect(&m_angle, &InkMotion::valueChanged, this, &TimeClockDial::positionHand);
    connect(&m_length, &InkMotion::valueChanged, this, &TimeClockDial::positionHand);
    connect(this, &QQuickItem::enabledChanged, this, [this] { if (!isEnabled()) cancel(); });
    connect(this, &QQuickItem::visibleChanged, this, [this] { if (!isVisible()) cancel(); });
}

TimeClockDial::~TimeClockDial()
{
    disconnect(this, nullptr, this, nullptr);
}

void TimeClockDial::configure(TimePickerState *state, TimePickerColors *colors, bool animate)
{
    const bool hour = !state || state->selection() == TimePickerSelectionMode::Hour;
    const bool dual = hour && state && state->is24hour();
    if (m_preview >= 0 && (!state || state != m_state || m_hour != hour || m_dual != dual)) {
        m_preview = -1;
        emit previewChanged();
    }
    if (state != m_state) {
        m_state = state;
        emit stateChanged();
    }
    if (colors != m_colors) {
        m_colors = colors;
        emit colorsChanged();
    }
    m_hour = hour;
    m_dual = dual;
    const qreal size = message::metric("timePicker.dialSize");
    const qreal handle = message::metric("timePicker.handle");
    const qreal center = message::metric("timePicker.center");
    m_outer = (size - handle) / 2 - message::metric("timePicker.focusOffset");
    setImplicitSize(size, size);
    m_face->setSize({size, size});
    m_face->setRadius(size / 2);
    m_face->setColor(colors->clockDialColor());
    m_hand->setPosition(boundingRect().center());
    m_track->setWidth(message::metric("timePicker.track"));
    m_track->setX(-m_track->width() / 2);
    m_handle->setSize({handle, handle});
    m_handle->setRadius(handle / 2);
    m_center->setSize({center, center});
    m_center->setPosition({-center / 2, -center / 2});
    m_center->setRadius(center / 2);
    m_dot->setSize(m_center->size());
    m_dot->setRadius(center / 2);
    m_dot->setPosition({(handle - center) / 2, (handle - center) / 2});
    m_dot->setColor(colors->clockDialSelectedContentColor());
    for (auto *part : {m_track, m_center, m_handle}) part->setColor(colors->selectorColor());

    const int count = dual ? 24 : 12;
    while (m_labels.size() < count) m_labels.append(new TimeLabel(this));
    while (m_labels.size() > count) delete m_labels.takeLast();
    const auto font = timeFont(Typography::instance()->bodyLarge());
    for (int i = 0; i < count; ++i) {
        auto *label = m_labels[i];
        const int n = hour ? i : i * 5;
        const auto text = !hour || (dual && !n) ? timeDigits(n) : QString::number(n ? n : 12);
        label->setSize({handle, handle});
        label->setPosition(QPointF((size - handle) / 2, (size - handle) / 2) + radial((i % 12) * 30, radius(n)));
        label->format(text, font, label->color());
    }
    pointTo(m_preview >= 0 ? m_preview : current(), animate && m_preview < 0);
    message::attached(this, "Accessible.role", int(QAccessible::Dial), parentItem());
    message::attached(this, "Accessible.name", hour ? QCoreApplication::translate("TimeClockDial", "Select hour")
                                                   : QCoreApplication::translate("TimeClockDial", "Select minute"), parentItem());
}

qreal TimeClockDial::radius(int n) const
{
    return m_dual && n >= 12 ? m_outer - m_handle->width() * .75 : m_outer;
}

int TimeClockDial::current() const
{
    if (!m_state) return 0;
    if (!m_hour) return m_state->minute();
    return m_dual ? m_state->hour() : m_state->hour() % 12;
}

void TimeClockDial::pointTo(int n, bool animate)
{
    const qreal angle = (n % divisions()) * 360. / divisions();
    const qreal from = m_angle.currentValue().toReal();
    // Keep the visual angle continuous across 11 -> 12, including reversals.
    const qreal nearest = angle + 360 * std::round((from - angle) / 360);
    auto *spec = Appearance::instance()->fastSpatial();
    m_angle.move(nearest, animate, spec);
    m_length.move(radius(n), animate, spec);
    m_dot->setVisible(!m_hour && n % 5);
    positionHand();
}

void TimeClockDial::positionHand()
{
    const qreal degrees = m_angle.currentValue().toReal();
    const qreal length = m_length.currentValue().toReal();
    const qreal r = m_handle->width() / 2;
    m_hand->setRotation(degrees);
    m_track->setHeight(length);
    m_track->setY(-length);
    m_handle->setPosition({-r, -length - r});
    if (!m_colors) return;
    const auto offset = m_hand->position() + radial(degrees, length) - QPointF(r, r);
    // The highlighted digit follows the moving handle, not the final selection.
    for (auto *label : std::as_const(m_labels)) {
        const auto delta = label->position() - offset;
        label->setColor(QPointF::dotProduct(delta, delta) < r * r ? m_colors->clockDialSelectedContentColor()
                                                                  : m_colors->clockDialUnselectedContentColor());
    }
}

int TimeClockDial::valueAt(QPointF point) const
{
    const auto delta = point - boundingRect().center();
    const qreal degrees = qRadiansToDegrees(std::atan2(delta.x(), -delta.y()));
    const int raw = qFloor(degrees * divisions() / 360 + .5);
    const int base = (raw + divisions()) % divisions();
    if (m_dual && std::hypot(delta.x(), delta.y()) < (radius(0) + radius(12)) / 2) return base + 12;
    if (!m_hour && !m_dragging) return ((base + 2) / 5 * 5) % 60;
    return base;
}

void TimeClockDial::previewAt(QPointF point)
{
    const int value = valueAt(point);
    if (m_preview == value) return;
    m_preview = value;
    pointTo(value, false);
    emit previewChanged();
}

void TimeClockDial::mousePressEvent(QMouseEvent *event)
{
    const auto delta = event->position() - boundingRect().center();
    if (!m_state || std::hypot(delta.x(), delta.y()) > width() / 2) {
        event->ignore();
        return;
    }
    forceActiveFocus(Qt::MouseFocusReason);
    m_origin = event->position();
    m_dragging = false;
    previewAt(m_origin);
    event->accept();
}

void TimeClockDial::mouseMoveEvent(QMouseEvent *event)
{
    if (m_preview < 0) return;
    const auto delta = event->position() - m_origin;
    if (std::hypot(delta.x(), delta.y()) > QGuiApplication::styleHints()->startDragDistance()) m_dragging = true;
    previewAt(event->position());
}

void TimeClockDial::mouseReleaseEvent(QMouseEvent *)
{
    if (m_preview < 0) return;
    const int value = m_preview;
    const auto pressedState = m_state;
    m_preview = -1;
    emit previewChanged();
    if (m_state != pressedState) return;
    if (m_state && m_hour) {
        m_state->setHour(m_dual ? value : value % 12 + (m_state->isPm() ? 12 : 0));
        if (m_state && m_state == pressedState) m_state->setSelection(TimePickerSelectionMode::Minute);
    } else if (m_state) {
        m_state->setMinute(value);
    }
    pointTo(current(), true);
}

void TimeClockDial::cancel()
{
    if (m_preview < 0) return;
    m_preview = -1;
    pointTo(current(), isVisible() && isEnabled());
    emit previewChanged();
}

void TimeClockDial::mouseUngrabEvent() { cancel(); }

} // namespace md3e
