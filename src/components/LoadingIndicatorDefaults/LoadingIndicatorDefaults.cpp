#include "LoadingIndicatorDefaults.h"

#include "../LoadingIndicator/LoadingShapes.h"
#include "Appearance.h"

namespace md3e {

LoadingIndicatorDefaults::LoadingIndicatorDefaults(QObject *parent) : QObject(parent)
{
    resolve();
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &LoadingIndicatorDefaults::resolve);
}

QObject *LoadingIndicatorDefaults::shapes() const
{
    return LoadingShapes::shared(this);
}

void LoadingIndicatorDefaults::resolve()
{
    const auto *spec = Appearance::instance()->loadingIndicator();
    const auto assign = [this](auto &field, const auto &value, auto changed) {
        if (field != value) {
            field = value;
            emit (this->*changed)();
        }
    };
    const qreal size = spec->property("containerSize").toReal();
    if (m_size != size) {
        m_size = size;
        emit containerWidthChanged();
        emit containerHeightChanged();
    }
    assign(m_indicatorSize, spec->property("indicatorSize").toReal(), &LoadingIndicatorDefaults::indicatorSizeChanged);
    assign(m_shape, Appearance::token("shapes.full").toReal(), &LoadingIndicatorDefaults::containerShapeChanged);
    assign(m_color, spec->property("indicatorColor").value<QColor>(), &LoadingIndicatorDefaults::indicatorColorChanged);
    assign(m_contained, spec->property("containedIndicatorColor").value<QColor>(),
           &LoadingIndicatorDefaults::containedIndicatorColorChanged);
    assign(m_container, spec->property("containedContainerColor").value<QColor>(),
           &LoadingIndicatorDefaults::containedContainerColorChanged);
}

} // namespace md3e
