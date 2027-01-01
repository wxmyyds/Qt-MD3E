#pragma once

#include "../ShortNavigationBarItem/ShortNavigationBarItem.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {
class WideNavigationRailItem : public NavigationItemBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool _isWideRailItem READ isWideRailItem CONSTANT FINAL)
    Q_PROPERTY(bool railExpanded READ railExpanded WRITE setRailExpanded NOTIFY railExpandedChanged REQUIRED FINAL)
    Q_PROPERTY(QVariant indicatorPadding READ indicatorPadding WRITE setIndicatorPadding NOTIFY indicatorPaddingChanged FINAL)
  public:
    explicit WideNavigationRailItem(QQuickItem *parent = nullptr);
    bool isWideRailItem() const { return true; }
    bool railExpanded() const { return m_railExpanded; }
    void setRailExpanded(bool value)
    {
        if (m_railExpanded == value)
            return;
        m_railExpanded = value;
        refresh();
        emit railExpandedChanged();
    }
    QVariant indicatorPadding() const { return m_indicatorPadding; }
    void setIndicatorPadding(const QVariant &value)
    {
        m_indicatorPaddingSet = true;
        if (m_indicatorPadding == value)
            return;
        m_indicatorPadding = value;
        refresh();
        emit indicatorPaddingChanged();
    }
  signals:
    void railExpandedChanged();
    void indicatorPaddingChanged();
  private:
    void arrange() override;
    bool m_railExpanded = false;
    QVariant m_indicatorPadding;
    bool m_indicatorPaddingSet = false;
};
} // namespace md3e
