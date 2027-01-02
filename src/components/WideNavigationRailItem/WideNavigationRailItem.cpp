#include "WideNavigationRailItem.h"

namespace md3e {
WideNavigationRailItem::WideNavigationRailItem(QQuickItem *parent) : NavigationItemBase(true, parent)
{
    connect(this, &WideNavigationRailItem::indicatorPaddingChanged, this, &WideNavigationRailItem::refresh);
    refresh();
}

void WideNavigationRailItem::arrange()
{
    const QVariantMap padding{{QStringLiteral("horizontal"), message::metric("navigationRail.horizontalLeadingSpace")},
                              {QStringLiteral("vertical"), m_railExpanded ? 16 : 4}};
    if (m_indicatorPadding.followsTheme() && m_indicatorPadding.update(padding))
        emit indicatorPaddingChanged();
    layout(m_railExpanded, indicatorPadding());
}
} // namespace md3e
