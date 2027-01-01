#include "FloatingToolbarDefaults.h"
#include "../FlexibleBottomAppBar/ToolbarItems.h"

namespace md3e {

FloatingToolbarDefaults::FloatingToolbarDefaults(QObject *parent) : QObject(parent)
{
    refresh();
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &FloatingToolbarDefaults::refresh);
}

void FloatingToolbarDefaults::refresh()
{
    auto *spec = Appearance::instance()->toolbar();
    const auto update = [this, spec](qreal &field, const char *key, auto changed) {
        const auto value = spec->property(key).toReal();
        if (field != value) {
            field = value;
            emit (this->*changed)();
        }
    };
    update(m_containerSize, "containerSize", &FloatingToolbarDefaults::containerSizeChanged);
    update(m_containerShape, "floatingShape", &FloatingToolbarDefaults::containerShapeChanged);
    update(m_containerExpandedElevation, "floatingElevation", &FloatingToolbarDefaults::containerExpandedElevationChanged);
    update(m_containerCollapsedElevation, "floatingElevation", &FloatingToolbarDefaults::containerCollapsedElevationChanged);
    update(m_containerExpandedElevationWithFab, "floatingWithFabElevation", &FloatingToolbarDefaults::containerExpandedElevationWithFabChanged);
    update(m_screenOffset, "horizontalMargin", &FloatingToolbarDefaults::screenOffsetChanged);
    update(m_scrollDistanceThreshold, "scrollThreshold", &FloatingToolbarDefaults::scrollDistanceThresholdChanged);
    const auto inset = spec->property("floatingPadding").toReal();
    const auto padding = ToolbarItems::padding(inset, inset);
    if (padding != m_padding) {
        m_padding = padding;
        emit contentPaddingChanged();
    }
}

FloatingToolbarColors *FloatingToolbarDefaults::standardFloatingToolbarColors(const QVariantMap &overrides) const
{
    return style::make<FloatingToolbarColors>(overrides);
}

FloatingToolbarColors *FloatingToolbarDefaults::vibrantFloatingToolbarColors(const QVariantMap &overrides) const
{
    auto *colors = new FloatingToolbarColors;
    colors->set_vibrant(true);
    style::apply(colors, overrides);
    return colors;
}

QObject *FloatingToolbarDefaults::animationSpec() const
{
    return Appearance::token("animation.expressiveFastSpatial").value<QObject *>();
}

} // namespace md3e
