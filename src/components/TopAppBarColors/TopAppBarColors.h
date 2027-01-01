#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class TopAppBarColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor containerColor READ containerColor WRITE setContainerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(QColor scrolledContainerColor READ scrolledContainerColor WRITE setScrolledContainerColor NOTIFY scrolledContainerColorChanged FINAL)
    Q_PROPERTY(QColor navigationIconContentColor READ navigationIconContentColor WRITE setNavigationIconContentColor NOTIFY navigationIconContentColorChanged FINAL)
    Q_PROPERTY(QColor titleContentColor READ titleContentColor WRITE setTitleContentColor NOTIFY titleContentColorChanged FINAL)
    Q_PROPERTY(QColor actionIconContentColor READ actionIconContentColor WRITE setActionIconContentColor NOTIFY actionIconContentColorChanged FINAL)
    Q_PROPERTY(QColor subtitleContentColor READ subtitleContentColor WRITE setSubtitleContentColor NOTIFY subtitleContentColorChanged FINAL)

  public:
    explicit TopAppBarColors(QObject *parent = nullptr);
    QColor containerColor() const { return m_containerColor.get(); }
    void setContainerColor(QColor value);
    QColor scrolledContainerColor() const { return m_scrolledContainerColor.get(); }
    void setScrolledContainerColor(QColor value);
    QColor navigationIconContentColor() const { return m_navigationIconContentColor.get(); }
    void setNavigationIconContentColor(QColor value);
    QColor titleContentColor() const { return m_titleContentColor.get(); }
    void setTitleContentColor(QColor value);
    QColor actionIconContentColor() const { return m_actionIconContentColor.get(); }
    void setActionIconContentColor(QColor value);
    QColor subtitleContentColor() const { return m_subtitleContentColor.get(); }
    void setSubtitleContentColor(QColor value);
    Q_INVOKABLE QColor containerColorFor(qreal colorTransitionFraction) const;
    Q_INVOKABLE TopAppBarColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void containerColorChanged();
    void scrolledContainerColorChanged();
    void navigationIconContentColorChanged();
    void titleContentColorChanged();
    void actionIconContentColorChanged();
    void subtitleContentColorChanged();

  private:
    void refresh();
    style::Value<QColor> m_containerColor;
    style::Value<QColor> m_scrolledContainerColor;
    style::Value<QColor> m_navigationIconContentColor;
    style::Value<QColor> m_titleContentColor;
    style::Value<QColor> m_actionIconContentColor;
    style::Value<QColor> m_subtitleContentColor;
};

} // namespace md3e
