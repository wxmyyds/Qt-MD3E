#include "SplitButtonShapes.h"

namespace md3e {

SplitButtonShapes::SplitButtonShapes(QObject *parent) : QObject(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SplitButtonShapes::refresh);
    refresh();
}

void SplitButtonShapes::refresh()
{
    if (m_shape.followsTheme() && m_shape.update(Appearance::token("shapes.full")))
        emit shapeChanged();
    if (m_pressedShape.followsTheme() && m_pressedShape.update(QVariant::fromValue(nullptr)))
        emit pressedShapeChanged();
    if (m_checkedShape.followsTheme() && m_checkedShape.update(QVariant::fromValue(nullptr)))
        emit checkedShapeChanged();
}

void SplitButtonShapes::setShape(QVariant value)
{
    if (!m_shape.assign(this, value, &SplitButtonShapes::shapeChanged))
        return;
    emit shapeChanged();
}

void SplitButtonShapes::setPressedShape(QVariant value)
{
    if (!m_pressedShape.assign(this, value, &SplitButtonShapes::pressedShapeChanged))
        return;
    emit pressedShapeChanged();
}

void SplitButtonShapes::setCheckedShape(QVariant value)
{
    if (!m_checkedShape.assign(this, value, &SplitButtonShapes::checkedShapeChanged))
        return;
    emit checkedShapeChanged();
}

SplitButtonShapes *SplitButtonShapes::copy(const QVariantMap &overrides) const
{
    auto *result = new SplitButtonShapes;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
