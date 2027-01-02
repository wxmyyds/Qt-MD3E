#pragma once

#include "../Button/ButtonReference.h"
#include "../TooltipBox/MessageItems.h"

namespace md3e {

class MenuLabel : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_CLASSINFO("DefaultProperty", "content")
    Q_PROPERTY(QQmlComponent *content READ content WRITE setContent NOTIFY contentChanged REQUIRED FINAL)
    Q_PROPERTY(QVariant padding READ padding WRITE setPadding NOTIFY paddingChanged FINAL)
  public:
    QQmlComponent *content() const { return m_content; }
    void setContent(QQmlComponent *content);
    QVariant padding() const;
    void setPadding(const QVariant &padding);
    void setContentItem(QQuickItem *item);
  signals:
    void contentChanged();
    void paddingChanged();
    void descriptionChanged();
  protected:
    explicit MenuLabel(bool group, QQuickItem *parent);
    void geometryChange(const QRectF &now, const QRectF &old) override;
    void componentComplete() override;
    QString description() const { return m_description; }
    int m_alignment = Qt::AlignVCenter | Qt::AlignLeft;
  protected slots:
    void refresh();
  private:
    void observeParent();
    const bool m_group;
    message::Direction m_direction;
    message::Slot *const m_slot;
    QPointer<QQmlComponent> m_content;
    QPointer<QQuickItem> m_colorSource;
    QString m_description;
    button::SpecValue m_padding;
    bool m_busy = false;
};

class DropdownMenuGroupLabel : public MenuLabel {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(int contentAlignment READ contentAlignment WRITE setContentAlignment NOTIFY contentAlignmentChanged FINAL)
  public:
    explicit DropdownMenuGroupLabel(QQuickItem *parent = nullptr) : MenuLabel(true, parent) {}
    int contentAlignment() const { return m_alignment; }
    void setContentAlignment(int value);
  signals:
    void contentAlignmentChanged();
};

class DropdownMenuItemTrailingLabel : public MenuLabel {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString _description READ description NOTIFY descriptionChanged FINAL)
  public:
    explicit DropdownMenuItemTrailingLabel(QQuickItem *parent = nullptr) : MenuLabel(false, parent) {}
};

} // namespace md3e
