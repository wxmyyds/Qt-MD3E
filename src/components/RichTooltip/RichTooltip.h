#pragma once

#include "../Button/ButtonReference.h"

#include <QtQml/qqmlregistration.h>

#include "../PlainTooltip/PlainTooltip.h"
#include "../RichTooltipColors/RichTooltipColors.h"

namespace md3e {
class RichTooltip : public TooltipBubble {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QQmlComponent *title READ title WRITE setTitle NOTIFY titleChanged FINAL)
    Q_PROPERTY(QQmlComponent *action READ action WRITE setAction NOTIFY actionChanged FINAL)
    Q_PROPERTY(QQmlComponent *text READ text WRITE setText NOTIFY textChanged FINAL)
    Q_PROPERTY(RichTooltipColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
  public:
    explicit RichTooltip(QQuickItem *parent = nullptr);
    QQmlComponent *title() const { return m_title; }
    void setTitle(QQmlComponent* value)
    {
        if (m_title == value)
            return;
        m_title = value;
        refresh();
        emit titleChanged();
    }
    QQmlComponent *action() const { return m_action; }
    void setAction(QQmlComponent* value)
    {
        if (m_action == value)
            return;
        m_action = value;
        refresh();
        emit actionChanged();
    }
    QQmlComponent *text() const { return m_text; }
    void setText(QQmlComponent* value)
    {
        if (m_text == value)
            return;
        m_text = value;
        refresh();
        emit textChanged();
    }
    RichTooltipColors *colors() const { return m_colors; }
    void setColors(RichTooltipColors* value);
  signals:
    void titleChanged();
    void actionChanged();
    void textChanged();
    void colorsChanged();
  private:
    void sync() override;
    QPointer<QQmlComponent> m_title;
    QPointer<QQmlComponent> m_action;
    QPointer<QQmlComponent> m_text;
    button::Reference<RichTooltipColors> m_colors;
};
} // namespace md3e
