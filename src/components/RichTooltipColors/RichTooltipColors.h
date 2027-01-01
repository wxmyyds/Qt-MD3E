#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class RichTooltipColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor contentColor READ contentColor WRITE setContentColor NOTIFY contentColorChanged FINAL)
    Q_PROPERTY(QColor titleContentColor READ titleContentColor WRITE setTitleContentColor NOTIFY titleContentColorChanged FINAL)
    Q_PROPERTY(QColor actionContentColor READ actionContentColor WRITE setActionContentColor NOTIFY actionContentColorChanged FINAL)

  public:
    explicit RichTooltipColors(QObject *parent = nullptr);
    QColor containerColor() const { return m_containerColor.get(); }
    void setContainerColor(QColor value);
    QColor contentColor() const { return m_contentColor.get(); }
    void setContentColor(QColor value);
    QColor titleContentColor() const { return m_titleContentColor.get(); }
    void setTitleContentColor(QColor value);
    QColor actionContentColor() const { return m_actionContentColor.get(); }
    void setActionContentColor(QColor value);
    Q_INVOKABLE RichTooltipColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void containerColorChanged();
    void contentColorChanged();
    void titleContentColorChanged();
    void actionContentColorChanged();

  private:
    void refresh();
    style::Value<QColor> m_containerColor;
    style::Value<QColor> m_contentColor;
    style::Value<QColor> m_titleContentColor;
    style::Value<QColor> m_actionContentColor;
};

} // namespace md3e
