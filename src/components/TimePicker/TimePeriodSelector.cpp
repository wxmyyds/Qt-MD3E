#include "TimePeriodSelector.h"
#include "../Button/ButtonSurface.h"
#include "../Checkbox/InkDrawing.h"
#include "../RippleEffect/RippleEffect.h"
#include "../TimePickerState/TimePickerState.h"
#include "../TooltipBox/MessageItems.h"

#include <QAccessible>
#include <QFontMetricsF>
#include <QPainter>
#include <QQmlContext>

namespace md3e {

QString timeDigits(int value)
{
    return QString::number(value).rightJustified(2, u'0');
}

QFont timeFont(TypeStyle *style, int pixels, QFont::Weight weight)
{
    QFont font;
    font.setFamily(style->family());
    font.setPixelSize(pixels ? pixels : style->pixelSize());
    font.setWeight(weight);
    return font;
}

TimeLabel::TimeLabel(QQuickItem *parent) : QQuickPaintedItem(parent) {}

void TimeLabel::format(const QString &text, const QFont &font, QColor color)
{
    if (m_text == text && m_font == font) {
        setColor(color);
        return;
    }
    m_text = text;
    m_font = font;
    m_color = color;
    const QFontMetricsF metrics(font);
    setImplicitSize(qCeil(metrics.horizontalAdvance(text)), qCeil(metrics.height()));
    update();
    emit changed();
}

void TimeLabel::setColor(QColor color)
{
    if (color == m_color) return;
    m_color = color;
    update();
    emit changed();
}

void TimeLabel::paint(QPainter *painter)
{
    painter->setFont(m_font);
    painter->setPen(m_color);
    painter->drawText(boundingRect(), Qt::AlignCenter, m_text);
}

TimeButton::TimeButton(QQuickItem *parent, const QString &name) : ButtonInput(parent), m_label(new TimeLabel(this))
{
    setObjectName(name);
    setAccessibleRole(QAccessible::RadioButton);
    auto *surface = background();
    surface->setTokens(nullptr); // The time selectors indicate keyboard focus with their state layer.
    surface->setAnimateSurface(false);
    surface->setObjectName(name + QStringLiteral("Surface"));
    // Unlike general buttons, the time selectors always ripple from the center.
    disconnect(this, &ButtonInput::downChanged, surface, nullptr);
    connect(this, &ButtonInput::pressed, this, [this] { background()->ripple()->startAt(width() / 2, height() / 2); });
    connect(this, &ButtonInput::released, surface->ripple(), &RippleEffect::finish);
    connect(this, &ButtonInput::canceled, surface->ripple(), &RippleEffect::clear);
    connect(&m_morph, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) { applyCorners(v.toReal()); });
}

void TimeButton::bind(QQmlContext *context)
{
    if (!qmlContext(this)) QQmlEngine::setContextForObject(this, context);
    ButtonInput::componentComplete();
    message::attached(this, "Accessible.checkable", true);
    message::attached(this, "Accessible.checked", m_selected);
    message::attached(m_label, "Accessible.ignored", true, this);
}

void TimeButton::configure(const QString &label, const QString &name, QFont font, bool selected,
                           QColor fill, QColor ink, const button::Corners &corners, bool animate)
{
    const bool changed = text() != label;
    m_label->setSize(size());
    m_label->format(label, font, ink);
    if (changed) emit textChanged();
    setAccessibleName(name);
    if (m_selected != selected) {
        m_selected = selected;
        message::attached(this, "Accessible.checked", selected);
        emit selectedChanged();
    }
    background()->setColor(fill);
    background()->setStateLayerColor(ink);
    background()->setRippleColor(ink);
    if (m_target == corners && (animate || m_morph.state() == QAbstractAnimation::Stopped)) return;
    m_morph.stop();
    m_from = background()->corners();
    m_target = corners;
    if (animate && m_target != m_from) {
        message::motion(m_morph, "fastSpatial", 0., 1.);
        m_morph.start();
    } else {
        applyCorners(1);
    }
}

void TimeButton::applyCorners(qreal progress)
{
    const auto radius = [&](int i) { return m_from[i] + (m_target[i] - m_from[i]) * progress; };
    background()->setTargetShape(QVariantMap{{QStringLiteral("topLeft"), radius(0)},
                                             {QStringLiteral("topRight"), radius(1)},
                                             {QStringLiteral("bottomRight"), radius(2)},
                                             {QStringLiteral("bottomLeft"), radius(3)}});
}

TimePeriodSelector::TimePeriodSelector(QQuickItem *parent)
    : QQuickItem(parent), m_frame(new InkRect(this, QStringLiteral("timePeriodFrame"))),
      m_am(new TimeButton(this, QStringLiteral("timePeriodAM"))),
      m_line(new InkRect(this, QStringLiteral("timePeriodDivider"))),
      m_pm(new TimeButton(this, QStringLiteral("timePeriodPM")))
{
    for (auto *button : {m_am, m_pm}) {
        connect(button, &ButtonInput::clicked, this, [this, button] {
            if (m_state && !button->selected())
                m_state->setHour(m_state->hour() % 12 + (button == m_pm ? 12 : 0));
        });
    }
}

void TimePeriodSelector::bind(QQmlContext *context)
{
    m_am->bind(context);
    m_pm->bind(context);
}

void TimePeriodSelector::configure(TimePickerState *state, QObject *colors, bool horizontal, qreal h,
                                   qreal selectedRadius, qreal unselectedRadius, bool animate)
{
    m_state = state;
    const auto color = [colors](const char *property) { return colors->property(property).value<QColor>(); };
    const QColor border = color("periodSelectorBorderColor");
    const bool vibrant = border == QColor(Qt::transparent);
    const qreal gap = vibrant ? 8 : 0;
    const qreal w = horizontal ? 216 : vibrant ? 56 : 52;
    setImplicitSize(w, horizontal ? 40 : qBound<qreal>(80, h, 120));
    setSize({w, h});
    m_frame->setVisible(!vibrant);
    m_frame->setSize(size());
    m_frame->setRadius(message::metric("shapes.small"));
    m_frame->border()->set(1, border);
    m_line->setVisible(!vibrant);
    m_line->setSize(horizontal ? QSizeF(1, h) : QSizeF(w, 1));
    m_line->setPosition(horizontal ? QPointF(w / 2, 0) : QPointF(0, h / 2));
    m_line->setColor(border);
    auto *style = Typography::instance()->titleMedium();
    const auto font = timeFont(style, 0, QFont::Weight(style->weight()));
    for (auto *button : {m_am, m_pm}) {
        const bool pm = button == m_pm;
        const bool selected = state && state->isPm() == pm;
        button->setSize(horizontal ? QSizeF((w - gap) / 2, h) : QSizeF(w, (h - gap) / 2));
        button->setPosition(pm ? QPointF(w - button->width(), h - button->height()) : QPointF());
        button::Corners corners;
        if (vibrant) {
            corners.fill(qMin(button->height() / 2, selected ? selectedRadius : unselectedRadius));
        } else if (horizontal) {
            corners = pm ? button::Corners{0, 8, 8, 0} : button::Corners{8, 0, 0, 8};
        } else {
            corners = pm ? button::Corners{0, 0, 8, 8} : button::Corners{8, 8, 0, 0};
        }
        const auto label = pm ? QStringLiteral("PM") : QStringLiteral("AM");
        button->configure(label, label, font, selected,
                          color(selected ? "periodSelectorSelectedContainerColor" : "periodSelectorUnselectedContainerColor"),
                          color(selected ? "periodSelectorSelectedContentColor" : "periodSelectorUnselectedContentColor"),
                          corners, animate);
    }
}

} // namespace md3e
