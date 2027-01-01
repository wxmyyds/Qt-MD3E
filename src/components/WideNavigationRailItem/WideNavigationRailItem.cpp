#include "WideNavigationRailItem.h"

namespace md3e {
WideNavigationRailItem::WideNavigationRailItem(QQuickItem *parent) : NavigationItemBase(true, parent) { refresh(); }

void WideNavigationRailItem::arrange()
{
    const QVariantMap padding{{QStringLiteral("horizontal"), message::metric("navigationRail.horizontalLeadingSpace")},
                              {QStringLiteral("vertical"), m_railExpanded ? 16 : 4}};
    if (!m_indicatorPaddingSet && m_indicatorPadding != padding) {
        m_indicatorPadding = padding;
        emit indicatorPaddingChanged();
    }
    layout(m_railExpanded, m_indicatorPadding);
}
} // namespace md3e
