#pragma once

#include "../WideNavigationRail/WideNavigationRail.h"
#include "../ModalWideNavigationRailProperties/ModalWideNavigationRailProperties.h"
#include "../TooltipBox/MessagePopup.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {
class ModalWideNavigationRail : public RailBase {
    Q_OBJECT
    QML_ELEMENT
    Q_CLASSINFO("DefaultProperty", "childrenData")
    Q_PROPERTY(QQmlListProperty<QObject> childrenData READ childrenData FINAL)
    Q_PROPERTY(bool _modalOpen READ modalOpen NOTIFY modalOpenChanged FINAL)
    Q_PROPERTY(bool hideOnCollapse READ hideOnCollapse WRITE setHideOnCollapse NOTIFY hideOnCollapseChanged FINAL)
    Q_PROPERTY(QVariant collapsedShape READ collapsedShape WRITE setCollapsedShape NOTIFY collapsedShapeChanged FINAL)
    Q_PROPERTY(QVariant expandedShape READ expandedShape WRITE setExpandedShape NOTIFY expandedShapeChanged FINAL)
    Q_PROPERTY(qreal expandedHeaderTopPadding READ expandedHeaderTopPadding WRITE setExpandedHeaderTopPadding NOTIFY expandedHeaderTopPaddingChanged FINAL)
    Q_PROPERTY(ModalWideNavigationRailProperties *expandedProperties READ expandedProperties WRITE setExpandedProperties NOTIFY expandedPropertiesChanged FINAL)
  public:
    explicit ModalWideNavigationRail(QQuickItem *parent = nullptr);
    QQmlListProperty<QObject> childrenData() { return message::data(m_column); }
    bool modalOpen() const { return m_open; }
    bool hideOnCollapse() const { return m_hideOnCollapse; }
    void setHideOnCollapse(bool value)
    {
        if (m_hideOnCollapse == value)
            return;
        m_hideOnCollapse = value;
        refresh();
        emit hideOnCollapseChanged();
    }
    QVariant collapsedShape() const { return m_collapsedShape; }
    void setCollapsedShape(const QVariant &value)
    {
        if (m_collapsedShape == value)
            return;
        m_collapsedShape = value;
        refresh();
        emit collapsedShapeChanged();
    }
    QVariant expandedShape() const { return m_expandedShape; }
    void setExpandedShape(const QVariant &value)
    {
        m_expandedShapeSet = true;
        if (m_expandedShape == value)
            return;
        m_expandedShape = value;
        refresh();
        emit expandedShapeChanged();
    }
    qreal expandedHeaderTopPadding() const { return m_expandedHeaderTopPadding; }
    void setExpandedHeaderTopPadding(qreal value)
    {
        if (m_expandedHeaderTopPadding == value)
            return;
        m_expandedHeaderTopPadding = value;
        refresh();
        emit expandedHeaderTopPaddingChanged();
    }
    ModalWideNavigationRailProperties *expandedProperties() const { return m_expandedProperties; }
    void setExpandedProperties(ModalWideNavigationRailProperties* value)
    {
        if (m_expandedProperties == value)
            return;
        m_expandedProperties = value;
        refresh();
        emit expandedPropertiesChanged();
    }
  signals:
    void modalOpenChanged();
    void hideOnCollapseChanged();
    void collapsedShapeChanged();
    void expandedShapeChanged();
    void expandedHeaderTopPaddingChanged();
    void expandedPropertiesChanged();
  private:
    void arrange() override;
    message::Popup *const m_popup;
    message::Surface *const m_inline;
    bool m_open = false;
    bool m_hideOnCollapse = false;
    QVariant m_collapsedShape = 0;
    QVariant m_expandedShape;
    bool m_expandedShapeSet = false;
    qreal m_expandedHeaderTopPadding = 0;
    QPointer<ModalWideNavigationRailProperties> m_expandedProperties;
};
} // namespace md3e
