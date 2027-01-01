#include "Switch.h"
#include "../RippleEffect/RippleEffect.h"
#include "../StateLayer/StateLayer.h"
#include "Appearance.h"

#include <QGuiApplication>
#include <QQmlContext>
#include <QQmlProperty>
#include <QStyleHints>
#include <utility>

namespace md3e {

class SwitchTrack final : public InkRect {
    Q_OBJECT
    Q_PROPERTY(QColor outline READ outline NOTIFY outlineChanged)
  public:
    explicit SwitchTrack(QQuickItem *parent) : InkRect(parent, QStringLiteral("switchTrack")) {}
    QColor outline() const { return m_outline; }
    void setOutline(const QColor &value)
    {
        if (std::exchange(m_outline, value) != value)
            emit outlineChanged();
    }
  signals:
    void outlineChanged();
  private:
    QColor m_outline;
};

Switch::Switch(QQuickItem *parent)
    : InkControl(QStringLiteral("switch"), parent), m_colors(this, new SwitchColors(this)), m_track(new SwitchTrack(this)),
      m_outline(new InkRect(m_track, QStringLiteral("switchOutline"))),
      m_focus(new InkRect(m_track, QStringLiteral("switchFocus"))), m_handle(new QQuickItem(m_track)),
      m_thumb(new InkRect(m_handle, QStringLiteral("switchThumb")))
{
    observe(m_colors);
    m_ripple->setBounded(false);
    m_layer->setParentItem(m_handle);
    m_ripple->setParentItem(m_handle);
    m_thumb->stackAfter(m_ripple);
    for (auto *motion : {&m_slide, &m_resize})
        connect(motion, &InkMotion::valueChanged, this, &Switch::updatePosition);
    for (auto *motion : {&m_fill, &m_stroke, &m_handleColor, &m_iconColor})
        connect(motion, &InkMotion::valueChanged, this, &Switch::updateColors);
    refresh();
}

void Switch::setChecked(bool value)
{
    if (std::exchange(m_checked, value) != value) {
        refresh();
        emit checkedChanged();
    }
}

void Switch::setOnCheckedChange(const QJSValue &value)
{
    if (m_callback.strictlyEquals(value))
        return;
    m_callback = value;
    setInteractive(value.isCallable());
    emit onCheckedChangeChanged();
}

void Switch::setColors(SwitchColors *value)
{
    if (m_colors == value)
        return;
    unobserve(m_colors);
    m_colors.set(this, value);
    observe(m_colors);
    refresh();
    emit colorsChanged();
}

void Switch::setThumbContent(QQmlComponent *component)
{
    if (m_content == component)
        return;
    if (m_content)
        disconnect(m_content, nullptr, this, nullptr);
    m_content = component;
    if (m_content) {
        connect(m_content, &QQmlComponent::statusChanged, this, &Switch::loadIcon);
        connect(m_content, &QObject::destroyed, this, [this] {
            m_content = nullptr;
            loadIcon();
            emit thumbContentChanged();
        });
    }
    loadIcon();
    emit thumbContentChanged();
}

void Switch::loadIcon()
{
    if (m_icon) {
        m_icon->setParentItem(nullptr);
        m_icon->deleteLater();
    }
    m_icon = load(m_content, m_thumb);
    if (m_icon)
        QQmlProperty::write(m_icon, QStringLiteral("Accessible.ignored"), true, qmlContext(m_icon));
    refresh();
}

bool Switch::handleMove(qreal from, qreal to)
{
    if (!m_drag && qAbs(to - from) <= QGuiApplication::styleHints()->startDragDistance())
        return false;
    const qreal x = (to - m_track->x()) / qMax<qreal>(1, m_track->width());
    m_drag = qBound<qreal>(0, mirrored() ? 1 - x : x, 1);
    refresh();
    return true;
}

void Switch::endMove(bool activate)
{
    m_request.reset();
    if (m_drag && activate)
        m_request = *m_drag > 0.5;
    m_drag.reset();
}

void Switch::activate()
{
    const bool next = m_request.value_or(!checked());
    m_request.reset();
    if (next != checked())
        invoke(m_callback, {next});
}

void Switch::updatePosition()
{
    const qreal centerX = m_track->height() / 2 + (m_track->width() - m_track->height()) * m_slide.currentValue().toReal();
    m_handle->setPosition({(mirrored() ? m_track->width() - centerX : centerX) - m_handle->width() / 2,
                           (m_track->height() - m_handle->height()) / 2});
    const qreal diameter = qMax<qreal>(0, m_resize.currentValue().toReal());
    center(m_thumb, m_handle, diameter);
    m_thumb->setRadius(diameter / 2);
    if (m_icon) {
        const auto size = Appearance::token("switchControl.iconSize").toReal();
        if (m_icon->metaObject()->indexOfProperty("iconSize") >= 0)
            m_icon->setProperty("iconSize", size);
        center(m_icon, m_thumb, size);
    }
}

void Switch::updateColors()
{
    if (!m_colors)
        return;
    const auto &c = *m_colors;
    const QColor fill = isEnabled() ? m_fill.currentValue().value<QColor>()
        : checked() ? c.disabledCheckedTrackColor() : c.disabledUncheckedTrackColor();
    const QColor outline = isEnabled() ? m_stroke.currentValue().value<QColor>()
        : checked() ? c.disabledCheckedBorderColor() : c.disabledUncheckedBorderColor();
    m_track->setColor(fill);
    m_track->setOutline(outline);
    // Keep the full track underneath a fading outline, including the edge.
    m_outline->border()->set(Appearance::token("switchControl.outlineWidth").toReal(), outline);
    m_thumb->setColor(isEnabled() ? m_handleColor.currentValue().value<QColor>()
        : checked() ? c.disabledCheckedThumbColor() : c.disabledUncheckedThumbColor());
    if (m_icon && m_icon->metaObject()->indexOfProperty("color") >= 0) {
        const QColor icon = isEnabled() ? m_iconColor.currentValue().value<QColor>()
            : checked() ? c.disabledCheckedIconColor() : c.disabledUncheckedIconColor();
        m_icon->setProperty("color", icon);
    }
}

void Switch::updateVisuals()
{
    auto *spec = Appearance::instance()->switchControl();
    const qreal minimum = interactive() ? spec->property("minimumTarget").toReal() : 0;
    const QSizeF track(spec->property("trackWidth").toReal(), spec->property("trackHeight").toReal());
    const auto target = track.expandedTo({minimum, minimum});
    setMetrics(target, target);
    setSemantics(QAccessible::CheckBox, checked());
    if (!m_colors)
        return;
    const auto &c = *m_colors;
    m_track->setSize(track);
    m_track->setPosition({(width() - track.width()) / 2, (height() - track.height()) / 2});
    m_track->setRadius(track.height() / 2);
    m_outline->setSize(track);
    m_outline->setRadius(track.height() / 2);
    m_focus->focusFrame(m_track, spec->property("focusOffset").toReal(), spec->property("focusThickness").toReal(),
                        track.height() / 2, spec->property("focusIndicatorColor").value<QColor>());
    m_focus->setVisible(focused());
    const qreal stateSize = spec->property("stateLayerSize").toReal();
    m_handle->setSize({stateSize, stateSize});
    const QColor state = checked() ? c.checkedTrackColor() : spec->property("uncheckedStateLayerColor").value<QColor>();
    setIndicatorFeedback(m_handle, stateSize, state);
    m_ripple->setColor(state);
    const bool animate = isComponentComplete() && isEnabled() && isVisible();
    auto *spatial = spec->property("spatialMotion").value<QObject *>();
    const qreal diameter = spec->property(pressed() ? "pressedSize" : m_icon ? "iconHandleSize"
                                                   : checked() ? "checkedSize" : "uncheckedSize").toReal();
    m_slide.move(m_drag.value_or(checked() ? 1.0 : 0.0), animate && !m_drag, spatial);
    m_resize.move(diameter, animate && interactive(), spatial);
    auto *motion = spec->property("colorMotion").value<QObject *>();
    QColor thumb = checked() ? c.checkedThumbColor() : c.uncheckedThumbColor();
    if ((hovered() || focused() || pressed())
        && thumb == spec->property(checked() ? "checkedThumbColor" : "uncheckedThumbColor").value<QColor>())
        thumb = spec->property(checked() ? "checkedActiveThumbColor" : "uncheckedActiveThumbColor").value<QColor>();
    m_fill.move(checked() ? c.checkedTrackColor() : c.uncheckedTrackColor(), animate, motion);
    m_stroke.move(checked() ? c.checkedBorderColor() : c.uncheckedBorderColor(), animate, motion);
    m_handleColor.move(thumb, animate, motion);
    m_iconColor.move(checked() ? c.checkedIconColor() : c.uncheckedIconColor(), animate, motion);
    updatePosition();
    updateColors();
}

} // namespace md3e

#include "Switch.moc"
