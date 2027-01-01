#include "SliderParts.h"

namespace md3e {

SliderPart::SliderPart(QQuickItem *parent) : QQuickItem(parent)
{
    setColors(new SliderColors(this));
    connect(this, &QQuickItem::enabledChanged, this, &SliderPart::paletteChanged);
}

SliderColors *SliderPart::colors() const { return m_colors; }

void SliderPart::setColors(SliderColors *colors)
{
    if (m_colors == colors)
        return;
    if (m_colors)
        disconnect(m_colors, nullptr, this, nullptr);
    m_colors.set(this, colors);
    if (m_colors) {
        for (const auto signal : {&SliderColors::thumbColorChanged, &SliderColors::activeTrackColorChanged,
                                  &SliderColors::inactiveTrackColorChanged, &SliderColors::activeTickColorChanged,
                                  &SliderColors::inactiveTickColorChanged, &SliderColors::disabledThumbColorChanged,
                                  &SliderColors::disabledActiveTrackColorChanged, &SliderColors::disabledInactiveTrackColorChanged,
                                  &SliderColors::disabledActiveTickColorChanged, &SliderColors::disabledInactiveTickColorChanged})
            connect(colors, signal, this, &SliderPart::paletteChanged);
        connect(colors, &QObject::destroyed, this, [this] {
            emit colorsChanged();
            emit paletteChanged();
        });
    }
    emit colorsChanged();
    emit paletteChanged();
}

void SliderPart::setSliderSize(int size)
{
    if (size == m_size)
        return;
    m_size = size;
    emit sliderSizeChanged();
}

} // namespace md3e
