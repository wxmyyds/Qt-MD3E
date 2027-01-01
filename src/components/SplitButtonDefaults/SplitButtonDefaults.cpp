#include "SplitButtonDefaults.h"
#include "SplitButtonStyle.h"

#include "../ButtonDefaults/ButtonDefaults.h"

namespace md3e {

SplitButtonDefaults *SplitButtonDefaults::instance()
{
    static SplitButtonDefaults defaults;
    return &defaults;
}

QVariantMap SplitButtonDefaults::splitSize(qreal height)
{
    return sizeTokens("splitButton.sizes", ButtonDefaults::instance()->_keyForHeight(height));
}

SplitButtonShapes *SplitButtonDefaults::shapes(const QVariantMap &overrides) const
{
    return style::make<SplitButtonShapes>(overrides);
}

SplitButtonShapes *SplitButtonDefaults::segmentShapes(qreal height, bool trailing)
{
    const auto values = [height, trailing] {
        const auto size = splitSize(height);
        const auto outer = Appearance::token("shapes.full");
        const auto corners = [&](const QVariant &inner) {
            const auto &start = trailing ? inner : outer;
            const auto &end = trailing ? outer : inner;
            return QVariantMap{{QStringLiteral("topStart"), start}, {QStringLiteral("topEnd"), end},
                               {QStringLiteral("bottomEnd"), end}, {QStringLiteral("bottomStart"), start}};
        };
        return QVariantMap{{QStringLiteral("shape"), corners(size.value(QStringLiteral("inner")))},
                           {QStringLiteral("pressedShape"), corners(size.value(QStringLiteral("active")))},
                           {QStringLiteral("checkedShape"), trailing ? outer : QVariant::fromValue(nullptr)}};
    };
    const auto initial = values();
    auto *result = style::make<SplitButtonShapes>(initial);
    splitbutton::followDefaults(result, initial, values);
    return result;
}

SplitButtonShapes *SplitButtonDefaults::leadingButtonShapesFor(qreal height) const
{
    return segmentShapes(height, false);
}

SplitButtonShapes *SplitButtonDefaults::trailingButtonShapesFor(qreal height) const
{
    return segmentShapes(height, true);
}

QVariantMap SplitButtonDefaults::leadingButtonContentPaddingFor(qreal height) const
{
    auto result = ButtonDefaults::instance()->contentPaddingFor(height);
    result.insert(QStringLiteral("end"), splitSize(height).value(QStringLiteral("endPadding")));
    return result;
}

QVariantMap SplitButtonDefaults::trailingButtonContentPaddingFor(qreal) const
{
    return padding(0, 0, 0, 0);
}

qreal SplitButtonDefaults::leadingButtonIconSizeFor(qreal height) const
{
    return ButtonDefaults::instance()->iconSizeFor(height);
}

qreal SplitButtonDefaults::trailingButtonIconSizeFor(qreal height) const
{
    return splitSize(height).value(QStringLiteral("arrow")).toReal();
}

qreal SplitButtonDefaults::trailingButtonWidthFor(qreal height) const
{
    return splitSize(height).value(QStringLiteral("width")).toReal();
}

} // namespace md3e
