#pragma once

#include "ActionItem.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {
class MenuItemBase : public message::ActionItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(bool _isMenuItem READ isMenuItem CONSTANT FINAL)
    Q_PROPERTY(bool _selectedState READ selectedState NOTIFY appearanceChanged FINAL)
    Q_PROPERTY(QColor _containerColor READ containerColor NOTIFY appearanceChanged FINAL)
    Q_PROPERTY(QColor _textColor READ textColor NOTIFY appearanceChanged FINAL)
    Q_PROPERTY(QColor _leadingColor READ leadingColor NOTIFY appearanceChanged FINAL)
    Q_PROPERTY(QQmlComponent *text READ text WRITE setText NOTIFY textChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *leadingIcon READ leadingIcon WRITE setLeadingIcon NOTIFY leadingIconChanged FINAL)
    Q_PROPERTY(QQmlComponent *supportingText READ supportingText WRITE setSupportingText NOTIFY supportingTextChanged FINAL)
    Q_PROPERTY(QQmlComponent *trailingContent READ trailingContent WRITE setTrailingContent NOTIFY trailingContentChanged FINAL)
    Q_PROPERTY(QVariant horizontalArrangement READ horizontalArrangement WRITE setHorizontalArrangement NOTIFY horizontalArrangementChanged FINAL)
    Q_PROPERTY(QVariant contentPadding READ contentPadding WRITE setContentPadding NOTIFY contentPaddingChanged FINAL)
  public:
    bool isMenuItem() const { return true; }
    bool selectedState() const { return m_selected; }
    QColor containerColor() const { return m_fill; }
    QColor textColor() const { return m_label->contentColor(); }
    QColor leadingColor() const { return m_leading->contentColor(); }
    QQmlComponent *text() const { return m_text; }
    void setText(QQmlComponent* value)
    {
        if (m_text == value)
            return;
        m_text = value;
        refresh();
        emit textChanged();
    }
    QQmlComponent *leadingIcon() const { return m_leadingIcon; }
    void setLeadingIcon(QQmlComponent* value)
    {
        if (m_leadingIcon == value)
            return;
        m_leadingIcon = value;
        refresh();
        emit leadingIconChanged();
    }
    QQmlComponent *supportingText() const { return m_supportingText; }
    void setSupportingText(QQmlComponent* value)
    {
        if (m_supportingText == value)
            return;
        m_supportingText = value;
        refresh();
        emit supportingTextChanged();
    }
    QQmlComponent *trailingContent() const { return m_trailingContent; }
    void setTrailingContent(QQmlComponent* value)
    {
        if (m_trailingContent == value)
            return;
        m_trailingContent = value;
        refresh();
        emit trailingContentChanged();
    }
    QVariant horizontalArrangement() const { return m_horizontalArrangement; }
    void setHorizontalArrangement(const QVariant &value)
    {
        m_horizontalArrangementSet = true;
        if (m_horizontalArrangement == value)
            return;
        m_horizontalArrangement = value;
        refresh();
        emit horizontalArrangementChanged();
    }
    QVariant contentPadding() const { return m_contentPadding; }
    void setContentPadding(const QVariant &value)
    {
        m_contentPaddingSet = true;
        if (m_contentPadding == value)
            return;
        m_contentPadding = value;
        refresh();
        emit contentPaddingChanged();
    }
  signals:
    void appearanceChanged();
    void textChanged();
    void leadingIconChanged();
    void supportingTextChanged();
    void trailingContentChanged();
    void horizontalArrangementChanged();
    void contentPaddingChanged();
  protected:
    explicit MenuItemBase(QQuickItem *parent);
    void layout(QAccessible::Role role, bool selected, QObject *colors, const QVariant &shape,
                QQmlComponent *activeIcon, QQmlComponent *trailing);
  private:
    void reveal(bool expanded, bool animated);
    void styleSlot(message::Slot *slot, QQmlComponent *component, const QColor &color, const char *style, qreal iconSize);
    void applyShape(qreal fraction);
    QQuickItem *const m_iconBox;
    message::Slot *const m_leading;
    message::Slot *const m_label;
    message::Slot *const m_support;
    message::Slot *const m_trailing;
    QVariantAnimation m_expand, m_opacity, m_color, m_shape;
    button::Corners m_from{}, m_to{};
    QColor m_fill;
    bool m_selected = false;
    bool m_showIcon = false;
    qreal m_expansion = 0;
    QPointer<QQmlComponent> m_text;
    QPointer<QQmlComponent> m_leadingIcon;
    QPointer<QQmlComponent> m_supportingText;
    QPointer<QQmlComponent> m_trailingContent;
    QVariant m_horizontalArrangement;
    bool m_horizontalArrangementSet = false;
    QVariant m_contentPadding;
    bool m_contentPaddingSet = false;
};
} // namespace md3e
