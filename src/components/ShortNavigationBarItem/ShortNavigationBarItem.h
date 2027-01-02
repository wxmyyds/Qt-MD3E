#pragma once

#include "../Button/ButtonReference.h"

#include "../DropdownMenuItem/ActionItem.h"
#include "../NavigationItemColors/NavigationItemColors.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {
class NavigationItemBase : public message::ActionItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QColor _iconColor READ iconColor NOTIFY colorsResolved FINAL)
    Q_PROPERTY(QColor _textColor READ textColor NOTIFY colorsResolved FINAL)
    Q_PROPERTY(bool selected READ selected WRITE setSelected NOTIFY selectedChanged REQUIRED FINAL)
    Q_PROPERTY(QJSValue onClick READ onClick WRITE setOnClick NOTIFY onClickChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *icon READ icon WRITE setIcon NOTIFY iconChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *label READ label WRITE setLabel NOTIFY labelChanged FINAL)
    Q_PROPERTY(int iconPosition READ iconPosition WRITE setIconPosition NOTIFY iconPositionChanged FINAL)
    Q_PROPERTY(NavigationItemColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
  public:
    QColor iconColor() const { return m_iconSlot->contentColor(); }
    QColor textColor() const { return m_labelSlot->contentColor(); }
    bool selected() const { return m_selected; }
    void setSelected(bool value)
    {
        if (m_selected == value)
            return;
        m_selected = value;
        refresh();
        emit selectedChanged();
    }
    QJSValue onClick() const { return m_onClick; }
    void setOnClick(const QJSValue &value)
    {
        if (m_onClick.strictlyEquals(value))
            return;
        m_onClick = value;
        refresh();
        emit onClickChanged();
    }
    QQmlComponent *icon() const { return m_icon; }
    void setIcon(QQmlComponent* value)
    {
        if (m_icon == value)
            return;
        m_icon = value;
        refresh();
        emit iconChanged();
    }
    QQmlComponent *label() const { return m_label; }
    void setLabel(QQmlComponent* value)
    {
        if (m_label == value)
            return;
        m_label = value;
        refresh();
        emit labelChanged();
    }
    int iconPosition() const { return m_iconPosition; }
    void setIconPosition(int value)
    {
        m_iconPositionSet = true;
        if (m_iconPosition == value)
            return;
        m_iconPosition = value;
        refresh();
        emit iconPositionChanged();
    }
    NavigationItemColors *colors() const { return m_colors; }
    void setColors(NavigationItemColors* value);
  signals:
    void colorsResolved();
    void selectedChanged();
    void onClickChanged();
    void iconChanged();
    void labelChanged();
    void iconPositionChanged();
    void colorsChanged();
  protected:
    explicit NavigationItemBase(bool rail, QQuickItem *parent);
    void layout(bool expanded, const QVariant &padding);
  private:
    void activate() override;
    void updatePill();
    const bool m_rail;
    message::Surface *const m_pill;
    message::Slot *const m_iconSlot;
    message::Slot *const m_labelSlot;
    QVariantAnimation m_motion;
    qreal m_progress = 0;
    bool m_target = false;
    bool m_selected = false;
    QJSValue m_onClick;
    QPointer<QQmlComponent> m_icon;
    QPointer<QQmlComponent> m_label;
    int m_iconPosition = 0;
    bool m_iconPositionSet = false;
    button::Reference<NavigationItemColors> m_colors;
};

class ShortNavigationBarItem : public NavigationItemBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool _isShortNavItem READ isShortNavItem CONSTANT FINAL)
  public:
    explicit ShortNavigationBarItem(QQuickItem *parent = nullptr);
    bool isShortNavItem() const { return true; }
  private:
    void arrange() override { layout(false, {}); }
};
} // namespace md3e
