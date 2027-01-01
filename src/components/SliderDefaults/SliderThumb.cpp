#include "SliderThumb.h"

#include "../Badge/BarSurface.h"
#include "../Button/ButtonDrawing.h"
#include "../Slider/SliderGeometry.h"

namespace md3e {

class SliderFocusRing final : public QQuickPaintedItem {
  public:
    using QQuickPaintedItem::QQuickPaintedItem;
    void paint(QPainter *painter) override
    {
        painter->setRenderHint(QPainter::Antialiasing);
        const qreal inset = thickness / 2;
        const auto rect = boundingRect().adjusted(inset, inset, -inset, -inset);
        const qreal radius = qMin(rect.width(), rect.height()) / 2;
        painter->setPen(QPen(color, thickness));
        painter->drawRoundedRect(rect, radius, radius);
    }
    qreal thickness = 0;
    QColor color;
};

SliderThumb::SliderThumb(QQuickItem *parent)
    : SliderPart(parent), m_handle(new BarSurface(this)), m_ring(new SliderFocusRing(this))
{
    m_ring->setObjectName(QStringLiteral("sliderFocusRing"));
    m_handle->setObjectName(QStringLiteral("sliderHandle"));
    connect(this, &SliderPart::sliderSizeChanged, this, &SliderThumb::refresh);
    connect(this, &SliderPart::paletteChanged, this, &SliderThumb::refresh);
    connect(this, &QQuickItem::implicitWidthChanged, this, &SliderThumb::thumbWidthChanged);
    connect(this, &QQuickItem::implicitHeightChanged, this, &SliderThumb::thumbHeightChanged);
    connect(&m_animation, &QVariantAnimation::valueChanged, this, [this](const QVariant &value) {
        m_span = value.toReal();
        layout();
    });
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SliderThumb::refresh);
    refresh();
}

void SliderThumb::refresh()
{
    const qreal thickness = Appearance::token("slider.handleWidth").toReal();
    const qreal length = slider::metric("slider.handleHeights", sliderSize());
    setImplicitSize(m_width.value_or(m_vertical ? length : thickness), m_height.value_or(m_vertical ? thickness : length));
    const bool narrow = isEnabled() && (m_pressed || m_visualFocus);
    const qreal ratio = narrow && thickness ? Appearance::token("slider.activeHandleWidth").toReal() / thickness : 1;
    const qreal target = (m_vertical ? thumbHeight() : thumbWidth()) * ratio;
    if (target != m_target) {
        m_target = target;
        m_animation.stop();
        auto *spec = Appearance::token("slider.motion").value<QObject *>();
        if (isComponentComplete() && window() && m_span && spec->property("duration").toInt() > 0)
            button::animate(m_animation, spec, m_span, target);
        else
            m_span = target;
    }
    m_handle->setColor(colors() ? colors()->resolvedThumbColor(isEnabled()) : QColor());
    m_ring->setVisible(isEnabled() && m_visualFocus);
    m_ring->thickness = Appearance::token("slider.focusThickness").toReal();
    m_ring->color = Appearance::token("slider.focusColor").value<QColor>();
    m_ring->update();
    layout();
}

void SliderThumb::layout()
{
    const QSizeF handle(m_vertical ? thumbWidth() : m_span, m_vertical ? m_span : thumbHeight());
    m_handle->setSize(handle);
    m_handle->setPosition({(width() - handle.width()) / 2, (height() - handle.height()) / 2});
    m_handle->setRadius(qMin(handle.width(), handle.height()) / 2);
    const qreal margin = Appearance::token("slider.focusOffset").toReal() + m_ring->thickness;
    m_ring->setSize(handle + QSizeF(2 * margin, 2 * margin));
    m_ring->setPosition(m_handle->position() - QPointF(margin, margin));
}

void SliderThumb::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size())
        layout();
}

void SliderThumb::setVertical(bool value)
{
    if (m_vertical == value)
        return;
    m_vertical = value;
    refresh();
    emit verticalChanged();
}

void SliderThumb::setPressed(bool value)
{
    if (m_pressed == value)
        return;
    m_pressed = value;
    refresh();
    emit pressedChanged();
}

void SliderThumb::setHovered(bool value)
{
    if (m_hovered == value)
        return;
    m_hovered = value;
    emit hoveredChanged();
}

void SliderThumb::setFocused(bool value)
{
    if (m_focused == value)
        return;
    m_focused = value;
    emit focusedChanged();
}

void SliderThumb::setVisualFocus(bool value)
{
    if (m_visualFocus == value)
        return;
    m_visualFocus = value;
    refresh();
    emit visualFocusChanged();
}

void SliderThumb::setThumbWidth(qreal value) { m_width = value; refresh(); }
void SliderThumb::resetThumbWidth() { m_width.reset(); refresh(); }
void SliderThumb::setThumbHeight(qreal value) { m_height = value; refresh(); }
void SliderThumb::resetThumbHeight() { m_height.reset(); refresh(); }

} // namespace md3e
