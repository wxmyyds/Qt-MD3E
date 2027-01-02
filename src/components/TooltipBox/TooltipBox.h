#pragma once

#include "MessagePopup.h"
#include "../TooltipState/TooltipState.h"
#include <QTimer>

namespace md3e {

class TooltipBox : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QQmlListProperty<QObject> content READ content FINAL)
    Q_PROPERTY(int positioning READ positioning WRITE setPositioning NOTIFY positioningChanged FINAL)
    Q_PROPERTY(qreal spacingBetweenTooltipAndAnchor READ spacingBetweenTooltipAndAnchor WRITE setSpacingBetweenTooltipAndAnchor NOTIFY spacingBetweenTooltipAndAnchorChanged FINAL)
    Q_PROPERTY(QQmlComponent *tooltip READ tooltip WRITE setTooltip NOTIFY tooltipChanged REQUIRED FINAL)
    Q_PROPERTY(TooltipState *state READ state WRITE setState NOTIFY stateChanged FINAL)
    Q_PROPERTY(bool focusable READ focusable WRITE setFocusable NOTIFY focusableChanged FINAL)
    Q_PROPERTY(bool enableUserInput READ enableUserInput WRITE setEnableUserInput NOTIFY enableUserInputChanged FINAL)
    Q_PROPERTY(bool hasAction READ hasAction WRITE setHasAction NOTIFY hasActionChanged FINAL)
  public:
    explicit TooltipBox(QQuickItem *parent = nullptr);
    ~TooltipBox() override;
    QQmlListProperty<QObject> content() { return message::data(m_anchor); }
    QQuickItem *anchorHost() const { return m_anchor; }
    void installTooltip(QQuickItem *item);
    int positioning() const { return m_positioning; }
    void setPositioning(int value)
    {
        if (m_positioning == value)
            return;
        m_positioning = value;
        refresh();
        emit positioningChanged();
    }
    qreal spacingBetweenTooltipAndAnchor() const { return m_spacingBetweenTooltipAndAnchor; }
    void setSpacingBetweenTooltipAndAnchor(qreal value)
    {
        m_spacingBetweenTooltipAndAnchorSet = true;
        if (m_spacingBetweenTooltipAndAnchor == value)
            return;
        m_spacingBetweenTooltipAndAnchor = value;
        refresh();
        emit spacingBetweenTooltipAndAnchorChanged();
    }
    QQmlComponent *tooltip() const { return m_tooltip; }
    void setTooltip(QQmlComponent* value)
    {
        if (m_tooltip == value)
            return;
        m_tooltip = value;
        refresh();
        emit tooltipChanged();
    }
    TooltipState *state() const { return m_state; }
    void setState(TooltipState* value);
    bool focusable() const { return m_focusable; }
    void setFocusable(bool value)
    {
        if (m_focusable == value)
            return;
        m_focusable = value;
        refresh();
        emit focusableChanged();
    }
    bool enableUserInput() const { return m_enableUserInput; }
    void setEnableUserInput(bool value)
    {
        if (m_enableUserInput == value)
            return;
        m_enableUserInput = value;
        refresh();
        emit enableUserInputChanged();
    }
    bool hasAction() const { return m_hasAction; }
    void setHasAction(bool value)
    {
        if (m_hasAction == value)
            return;
        m_hasAction = value;
        refresh();
        emit hasActionChanged();
    }
  signals:
    void positioningChanged();
    void spacingBetweenTooltipAndAnchorChanged();
    void tooltipChanged();
    void stateChanged();
    void focusableChanged();
    void enableUserInputChanged();
    void hasActionChanged();
  protected:
    void componentComplete() override;
    void geometryChange(const QRectF &now, const QRectF &old) override;
    void hoverEnterEvent(QHoverEvent *event) override;
    void hoverLeaveEvent(QHoverEvent *event) override;
  private slots:
    void refresh();
    void focusChangedOnAnchor();
  private:
    void updateAnchor();
    void reposition();
    void updateTimers();
    QQuickItem *const m_anchor;
    message::Popup *const m_popup;
    message::Slot *const m_tip;
    message::Direction *const m_direction;
    QPointer<QQuickItem> m_child;
    QTimer m_show, m_hide;
    bool m_hovered = false;
    bool m_busy = false;
    bool m_native = false;
    int m_positioning = 0;
    qreal m_spacingBetweenTooltipAndAnchor = 0;
    bool m_spacingBetweenTooltipAndAnchorSet = false;
    QPointer<QQmlComponent> m_tooltip;
    QPointer<TooltipState> m_state;
    bool m_focusable = false;
    bool m_enableUserInput = true;
    bool m_hasAction = false;
};
} // namespace md3e
