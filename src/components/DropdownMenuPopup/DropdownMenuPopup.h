#pragma once

#include "../Button/ButtonReference.h"

#include "MenuViewport.h"
#include "../TooltipBox/MessagePopup.h"
#include "../DropdownMenuPopupPositionProvider/DropdownMenuPopupPositionProvider.h"
#include <QParallelAnimationGroup>
#include <QPropertyAnimation>
#include <QtQml/qqmlregistration.h>

namespace md3e {
class MenuItemBase;
class MenuPopupBase : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(bool expanded READ expanded WRITE setExpanded NOTIFY expandedChanged REQUIRED FINAL)
    Q_PROPERTY(QJSValue onDismissRequest READ onDismissRequest WRITE setOnDismissRequest NOTIFY onDismissRequestChanged REQUIRED FINAL)
    Q_PROPERTY(QVariant properties READ properties WRITE setProperties NOTIFY propertiesChanged FINAL)
  public:
    ~MenuPopupBase() override;
    QQmlListProperty<QObject> content() { return message::data(m_column); }
    bool expanded() const { return m_expanded; }
    void setExpanded(bool value);
    QJSValue onDismissRequest() const { return m_onDismissRequest; }
    void setOnDismissRequest(const QJSValue &value)
    {
        if (m_onDismissRequest.strictlyEquals(value))
            return;
        m_onDismissRequest = value;
        refresh();
        emit onDismissRequestChanged();
    }
    QVariant properties() const { return m_properties.get(); }
    void setProperties(const QVariant &value)
    {
        if (m_properties.assign(this, value, &MenuPopupBase::propertiesChanged))
            emit propertiesChanged();
    }
  signals:
    void expandedChanged();
    void onDismissRequestChanged();
    void propertiesChanged();
  protected:
    explicit MenuPopupBase(bool classic, QQuickItem *parent);
    void componentComplete() override;
    virtual void styleSurface() {}
    void useProvider(DropdownMenuPopupPositionProvider *provider);
    void useScrollState(QObject *state);
    message::Popup *const m_popup;
    message::Viewport *const m_view;
    message::Surface *const m_surface;
    button::Reference<DropdownMenuPopupPositionProvider> m_provider;
    QPointer<QObject> m_scrollState;
  protected slots:
    void refresh();
    void restoreScroll();
  private:
    bool option(const char *key) const;
    void transition();
    void dismiss(const char *key);
    QList<MenuItemBase *> items() const;
    void focusVisible(bool initial);
    void navigate(QKeyEvent *event);
    message::Column *const m_column;
    message::Direction *const m_direction;
    QParallelAnimationGroup m_motion;
    QPropertyAnimation *const m_opacity;
    QVariantAnimation *const m_zoom;
    bool m_busy = false;
    bool m_writing = false;
    bool m_navigating = false;
    bool m_present = false;
    bool m_expanded = false;
    QJSValue m_onDismissRequest;
    button::SpecValue m_properties;
};

class DropdownMenuPopup : public MenuPopupBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(DropdownMenuPopupPositionProvider *popupPositionProvider READ popupPositionProvider WRITE setPopupPositionProvider NOTIFY popupPositionProviderChanged FINAL)
  public:
    explicit DropdownMenuPopup(QQuickItem *parent = nullptr);
    DropdownMenuPopupPositionProvider *popupPositionProvider() const { return m_provider; }
    void setPopupPositionProvider(DropdownMenuPopupPositionProvider *provider);
  signals:
    void popupPositionProviderChanged();
};
} // namespace md3e
