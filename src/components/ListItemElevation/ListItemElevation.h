#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class ListItemElevation : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal elevation READ elevation WRITE setElevation NOTIFY elevationChanged FINAL)
    Q_PROPERTY(qreal draggedElevation READ draggedElevation WRITE setDraggedElevation NOTIFY draggedElevationChanged FINAL)

  public:
    explicit ListItemElevation(QObject *parent = nullptr);
    qreal elevation() const { return m_elevation.get(); }
    void setElevation(qreal value);
    qreal draggedElevation() const { return m_draggedElevation.get(); }
    void setDraggedElevation(qreal value);
    Q_INVOKABLE ListItemElevation *copy(const QVariantMap &overrides = {}) const;

  signals:
    void elevationChanged();
    void draggedElevationChanged();

  private:
    void refresh();
    style::Value<qreal> m_elevation;
    style::Value<qreal> m_draggedElevation;
};

} // namespace md3e
