#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class FloatingToolbarColors : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool _vibrant READ _vibrant WRITE set_vibrant NOTIFY _vibrantChanged FINAL)
    Q_PROPERTY(QColor toolbarContainerColor READ toolbarContainerColor WRITE setToolbarContainerColor NOTIFY toolbarContainerColorChanged FINAL)
    Q_PROPERTY(QColor toolbarContentColor READ toolbarContentColor WRITE setToolbarContentColor NOTIFY toolbarContentColorChanged FINAL)
    Q_PROPERTY(QColor fabContainerColor READ fabContainerColor WRITE setFabContainerColor NOTIFY fabContainerColorChanged FINAL)
    Q_PROPERTY(QColor fabContentColor READ fabContentColor WRITE setFabContentColor NOTIFY fabContentColorChanged FINAL)

  public:
    explicit FloatingToolbarColors(QObject *parent = nullptr);
    bool _vibrant() const { return m__vibrant.get(); }
    void set_vibrant(bool value);
    QColor toolbarContainerColor() const { return m_toolbarContainerColor.get(); }
    void setToolbarContainerColor(QColor value);
    QColor toolbarContentColor() const { return m_toolbarContentColor.get(); }
    void setToolbarContentColor(QColor value);
    QColor fabContainerColor() const { return m_fabContainerColor.get(); }
    void setFabContainerColor(QColor value);
    QColor fabContentColor() const { return m_fabContentColor.get(); }
    void setFabContentColor(QColor value);
    Q_INVOKABLE FloatingToolbarColors *copy(const QVariantMap &overrides = {}) const;

  signals:
    void _vibrantChanged();
    void toolbarContainerColorChanged();
    void toolbarContentColorChanged();
    void fabContainerColorChanged();
    void fabContentColorChanged();

  private:
    void refresh();
    style::Value<bool> m__vibrant;
    style::Value<QColor> m_toolbarContainerColor;
    style::Value<QColor> m_toolbarContentColor;
    style::Value<QColor> m_fabContainerColor;
    style::Value<QColor> m_fabContentColor;
};

} // namespace md3e
