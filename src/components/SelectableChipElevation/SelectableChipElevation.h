#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class SelectableChipElevation : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal elevation READ elevation WRITE setElevation NOTIFY elevationChanged FINAL)
    Q_PROPERTY(qreal pressedElevation READ pressedElevation WRITE setPressedElevation NOTIFY pressedElevationChanged FINAL)
    Q_PROPERTY(qreal focusedElevation READ focusedElevation WRITE setFocusedElevation NOTIFY focusedElevationChanged FINAL)
    Q_PROPERTY(qreal hoveredElevation READ hoveredElevation WRITE setHoveredElevation NOTIFY hoveredElevationChanged FINAL)
    Q_PROPERTY(qreal draggedElevation READ draggedElevation WRITE setDraggedElevation NOTIFY draggedElevationChanged FINAL)
    Q_PROPERTY(qreal disabledElevation READ disabledElevation WRITE setDisabledElevation NOTIFY disabledElevationChanged FINAL)

  public:
    enum class Variant { Input, Filter, Elevated };
    explicit SelectableChipElevation(QObject *parent = nullptr);
    explicit SelectableChipElevation(Variant variant, QObject *parent = nullptr);
    qreal elevation() const { return m_elevation.get(); }
    void setElevation(qreal value);
    qreal pressedElevation() const { return m_pressedElevation.get(); }
    void setPressedElevation(qreal value);
    qreal focusedElevation() const { return m_focusedElevation.get(); }
    void setFocusedElevation(qreal value);
    qreal hoveredElevation() const { return m_hoveredElevation.get(); }
    void setHoveredElevation(qreal value);
    qreal draggedElevation() const { return m_draggedElevation.get(); }
    void setDraggedElevation(qreal value);
    qreal disabledElevation() const { return m_disabledElevation.get(); }
    void setDisabledElevation(qreal value);
    Q_INVOKABLE qreal resolve(bool enabled, bool hovered, bool focused, bool pressed, bool dragged) const;
    Q_INVOKABLE SelectableChipElevation *copy(const QVariantMap &overrides = {}) const;

  signals:
    void elevationChanged();
    void pressedElevationChanged();
    void focusedElevationChanged();
    void hoveredElevationChanged();
    void draggedElevationChanged();
    void disabledElevationChanged();

  private:
    void refresh();
    const Variant m_variant;
    style::Value<qreal> m_elevation;
    style::Value<qreal> m_pressedElevation;
    style::Value<qreal> m_focusedElevation;
    style::Value<qreal> m_hoveredElevation;
    style::Value<qreal> m_draggedElevation;
    style::Value<qreal> m_disabledElevation;
};

} // namespace md3e
