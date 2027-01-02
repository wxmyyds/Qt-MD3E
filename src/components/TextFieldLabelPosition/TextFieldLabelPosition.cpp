#include "TextFieldLabelPosition.h"

namespace md3e {
namespace {

QVariantMap position(const QString &mode, bool minimized, int minimizedAlignment, int expandedAlignment)
{
    return {{QStringLiteral("mode"), mode},
            {QStringLiteral("above"), mode == QStringLiteral("above")},
            {QStringLiteral("cutout"), mode == QStringLiteral("cutout")},
            {QStringLiteral("isAlwaysMinimized"), minimized},
            {QStringLiteral("minimizedAlignment"), minimizedAlignment},
            {QStringLiteral("expandedAlignment"), expandedAlignment}};
}

} // namespace

QVariantMap TextFieldLabelPosition::inside(bool minimized, int small, int large)
{
    return position(QStringLiteral("inside"), minimized, small, large);
}

QVariantMap TextFieldLabelPosition::cutout(bool minimized, int small, int large)
{
    return position(QStringLiteral("cutout"), minimized, small, large);
}

QVariantMap TextFieldLabelPosition::above(int alignment)
{
    return position(QStringLiteral("above"), true, alignment, alignment);
}

} // namespace md3e
