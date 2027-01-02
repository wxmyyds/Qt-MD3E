#include "CheckboxBase.h"
#include "CheckboxDefaults.h"
#include "../RippleEffect/RippleEffect.h"
#include "Appearance.h"
#include "ThemeController.h"

#include <QPainter>
#include <QPainterPath>
#include <utility>

namespace md3e {

class CheckboxMark final : public QQuickPaintedItem {
  public:
    explicit CheckboxMark(QQuickItem *parent) : QQuickPaintedItem(parent)
    {
        setObjectName(QStringLiteral("checkboxMark"));
        setAntialiasing(true);
        setOpacity(0);
    }

    void setTick(qreal value)
    {
        if (std::exchange(m_tick, value) != value)
            update();
    }

    void setStroke(const QColor &color, qreal width)
    {
        if (m_color == color && m_width == width)
            return;
        m_color = color;
        m_width = width;
        update();
    }

    void paint(QPainter *painter) override
    {
        if (m_width <= 0 || !m_color.alpha())
            return;
        painter->setRenderHint(QPainter::Antialiasing);
        painter->setPen(QPen(m_color, m_width, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin));
        const qreal x = width() / 18, y = height() / 18;
        QPainterPath path;
        path.moveTo(x * (4 - m_tick * 0.5), 9 * y);
        path.lineTo(x * (9 - 2 * m_tick), y * (9 + 4 * m_tick));
        path.lineTo(x * (14 + m_tick * 0.5), y * (9 - 4 * m_tick));
        painter->drawPath(path);
    }

  private:
    qreal m_tick = 1;
    qreal m_width = 0;
    QColor m_color;
};

CheckboxBase::CheckboxBase(QQuickItem *parent)
    : InkControl(QStringLiteral("checkbox"), parent), m_colors(this, new CheckboxColors(this)),
      m_focus(new InkRect(this, QStringLiteral("checkboxFocus"))),
      m_box(new InkRect(this, QStringLiteral("checkboxBox"))), m_mark(new CheckboxMark(m_box)),
      m_markWidth(CheckboxDefaults::instance()->strokeWidth()), m_outlineWidth(m_markWidth)
{
    m_ripple->setBounded(false);
    observe(m_colors);
    connect(&m_fill, &InkMotion::valueChanged, this, [this](const QVariant &v) { m_box->setColor(v.value<QColor>()); });
    connect(&m_tick, &InkMotion::valueChanged, this, [this](const QVariant &v) { m_mark->setTick(v.toReal()); });
    connect(&m_opacity, &InkMotion::valueChanged, this, [this](const QVariant &v) { m_mark->setOpacity(v.toReal()); });
    refresh();
}

void CheckboxBase::setColors(CheckboxColors *value)
{
    if (m_colors == value)
        return;
    unobserve(m_colors);
    m_colors.set(this, value);
    observe(m_colors);
    refresh();
    emit colorsChanged();
}

void CheckboxBase::setCheckmarkStrokeWidth(qreal width)
{
    if (std::exchange(m_markWidth, width) != width) {
        refresh();
        emit checkmarkStrokeWidthChanged();
    }
}

void CheckboxBase::setOutlineStrokeWidth(qreal width)
{
    if (std::exchange(m_outlineWidth, width) != width) {
        refresh();
        emit outlineStrokeWidthChanged();
    }
}

void CheckboxBase::setToggleState(int state)
{
    if (std::exchange(m_state, state) != state) {
        refresh();
        emit toggleStateChanged();
    }
}

void CheckboxBase::updateVisuals()
{
    auto *spec = Appearance::instance()->checkBox();
    const qreal side = spec->property("size").toReal();
    const qreal target = interactive() ? spec->property("minimumTarget").toReal() : side + 4;
    setMetrics({target, target}, {target, target});
    setSemantics(QAccessible::CheckBox, m_state == ToggleableState::On, indeterminate());
    if (!m_colors)
        return;
    auto *palette = ThemeController::instance()->colors();
    const auto &c = *m_colors;
    QColor fill = selected() ? c.checkedBoxColor() : c.uncheckedBoxColor();
    QColor border = selected() ? c.checkedBorderColor() : c.uncheckedBorderColor();
    QColor mark = selected() ? c.checkedCheckmarkColor() : c.uncheckedCheckmarkColor();
    if (!isEnabled()) {
        fill = indeterminate() ? c.disabledIndeterminateBoxColor()
            : selected() ? c.disabledCheckedBoxColor() : c.disabledUncheckedBoxColor();
        border = indeterminate() ? c.disabledIndeterminateBorderColor()
            : selected() ? c.disabledBorderColor() : c.disabledUncheckedBorderColor();
        mark = palette->surface();
    } else if (!selected() && (hovered() || focused() || pressed()) && border == palette->onSurfaceVariant()) {
        border = palette->onSurface();
    }
    setIndicatorFeedback(this, spec->property("stateLayerSize").toReal(),
                         selected() ? c.checkedBoxColor() : palette->onSurface());
    m_ripple->setColor(selected() ? palette->onSurface() : c.checkedBoxColor());
    center(m_box, this, side);
    m_box->setRadius(spec->property("radius").toReal());
    m_box->border()->set(selected() ? 0 : m_outlineWidth, border);
    m_mark->setSize(m_box->size());
    m_mark->setStroke(mark, m_markWidth);
    m_focus->focusFrame(m_box, spec->property("focusOffset").toReal(), spec->property("focusThickness").toReal(),
                        m_box->radius(), palette->secondary());
    m_focus->setVisible(focused());
    const bool animate = isComponentComplete() && isVisible();
    const int duration = spec->property("transitionDuration").toInt();
    const auto curve = Appearance::token("curves.expressiveFastEffects").toList();
    m_fill.move(fill, animate && isEnabled(), duration, curve);
    m_tick.move(indeterminate() ? 0.0 : 1.0, animate, duration, curve);
    m_opacity.move(selected() ? 1.0 : 0.0, animate, duration, curve);
}

} // namespace md3e
