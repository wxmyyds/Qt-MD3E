#include "SliderValueIndicator.h"

#include "Appearance.h"
#include "../Button/ButtonDrawing.h"
#include <QPainter>

namespace md3e {

SliderValueIndicator::SliderValueIndicator(QQuickItem *parent) : QQuickPaintedItem(parent)
{
    setAntialiasing(true);
    setTransformOrigin(Bottom);
    connect(&m_motion, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) { apply(v.toReal()); });
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SliderValueIndicator::refresh);
    apply(0);
    refresh();
}

void SliderValueIndicator::refresh()
{
    m_font.setFamily(Appearance::token("slider.valueIndicatorFont.family").toString());
    m_font.setPixelSize(Appearance::token("slider.valueIndicatorFont.pixelSize").toInt());
    m_font.setWeight(QFont::Weight(Appearance::token("slider.valueIndicatorFont.weight").toInt()));
    m_font.setLetterSpacing(QFont::AbsoluteSpacing, Appearance::token("slider.valueIndicatorFont.letterSpacing").toReal());
    m_foreground = Appearance::token("slider.valueIndicatorTextColor").value<QColor>();
    const auto background = Appearance::token("slider.valueIndicatorColor").value<QColor>();
    if (m_background != background) {
        m_background = background;
        emit colorChanged();
    }
    setImplicitSize(qMax(Appearance::token("slider.valueIndicatorWidth").toReal(),
                         QFontMetricsF(m_font).horizontalAdvance(m_text) + 24),
                    Appearance::token("slider.valueIndicatorHeight").toReal());
    update();
}

void SliderValueIndicator::setText(const QString &text)
{
    if (m_text == text)
        return;
    m_text = text;
    refresh();
    emit textChanged();
}

void SliderValueIndicator::apply(qreal fraction)
{
    setOpacity(fraction);
    setScale(.85 + .15 * fraction);
    setVisible(fraction > .01);
}

void SliderValueIndicator::setShown(bool shown)
{
    if (m_shown == shown)
        return;
    m_shown = shown;
    m_motion.stop();
    auto *motion = Appearance::token("slider.motion").value<QObject *>();
    if (!isComponentComplete() || motion->property("duration").toInt() <= 0)
        apply(shown ? 1 : 0);
    else
        button::animate(m_motion, motion, opacity(), shown ? 1. : 0.);
    emit shownChanged();
}

void SliderValueIndicator::paint(QPainter *painter)
{
    painter->setRenderHint(QPainter::Antialiasing);
    painter->setPen(Qt::NoPen);
    painter->setBrush(m_background);
    painter->drawRoundedRect(boundingRect(), radius(), radius());
    painter->setFont(m_font);
    painter->setPen(m_foreground);
    painter->drawText(boundingRect(), Qt::AlignCenter, m_text);
}

} // namespace md3e
