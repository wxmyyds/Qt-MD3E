#pragma once

#include "../Style/Defaults.h"
#include "../ListItemColors/ListItemColors.h"
#include "../ListItemElevation/ListItemElevation.h"
#include "../ListItemShapes/ListItemShapes.h"

namespace md3e {

class ListItemDefaults : public style::Defaults {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QVariantMap contentPadding READ contentPadding NOTIFY tokensChanged FINAL)
    Q_PROPERTY(qreal segmentedGap READ segmentedGap NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor containerColor READ containerColor NOTIFY tokensChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor NOTIFY tokensChanged FINAL)
  public:
    using style::Defaults::Defaults;
    QVariantMap contentPadding() const
    {
        const auto x = Appearance::token("list.horizontalPadding").toReal();
        const auto y = Appearance::token("list.verticalPadding").toReal();
        return padding(x, y, x, y);
    }
    qreal segmentedGap() const { return Appearance::token("list.segmentedGap").toReal(); }
    QColor containerColor() const { return Appearance::token("list.containerColor").value<QColor>(); }
    QColor contentColor() const { return Appearance::token("list.labelColor").value<QColor>(); }
    Q_INVOKABLE ListItemColors *colors(const QVariantMap &overrides = {}) const { return style::make<ListItemColors>(overrides); }
    Q_INVOKABLE ListItemColors *segmentedColors(const QVariantMap &overrides = {}) const { return colors(overrides); }
    Q_INVOKABLE ListItemShapes *shapes(const QVariantMap &overrides = {}) const { return style::make<ListItemShapes>(overrides); }
    Q_INVOKABLE ListItemElevation *elevation(const QVariantMap &overrides = {}) const { return style::make<ListItemElevation>(overrides); }
    Q_INVOKABLE QString verticalAlignment() const { return QStringLiteral("auto"); }
    Q_INVOKABLE ListItemShapes *segmentedShapes(int index, int count, ListItemShapes *defaultShapes = nullptr) const
    {
        const auto outer = Appearance::token("list.outerRadius");
        const auto corners = [&](const QVariant &shape) {
            const auto inner = shape.canConvert<double>() ? shape : shape.toMap().value("topStart", Appearance::token("list.innerRadius"));
            const auto top = index <= 0 ? outer : inner;
            const auto bottom = count <= 1 || index >= count - 1 ? outer : inner;
            return QVariantMap{{"topStart", top}, {"topEnd", top}, {"bottomStart", bottom}, {"bottomEnd", bottom}};
        };
        auto *result = defaultShapes ? defaultShapes->copy() : shapes();
        result->setShape(corners(result->shape()));
        result->setHoveredShape(corners(result->hoveredShape()));
        return result;
    }
};

} // namespace md3e
