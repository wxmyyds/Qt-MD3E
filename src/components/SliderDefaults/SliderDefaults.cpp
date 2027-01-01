#include "SliderDefaults.h"

#include "Appearance.h"

namespace md3e {

SliderDefaults::SliderDefaults(QObject *parent)
    : QObject(parent), m_size(Appearance::token("slider.stopSize").toReal())
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, [this] {
        const qreal size = Appearance::token("slider.stopSize").toReal();
        if (size == m_size)
            return;
        m_size = size;
        emit trackStopIndicatorSizeChanged();
        emit tickSizeChanged();
    });
}

SliderColors *SliderDefaults::colors(const QVariantMap &overrides) const
{
    return style::make<SliderColors>(overrides);
}

} // namespace md3e
