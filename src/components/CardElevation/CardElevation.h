#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class CardElevation : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal defaultElevation READ defaultElevation WRITE setDefaultElevation NOTIFY defaultElevationChanged FINAL)
    Q_PROPERTY(qreal pressedElevation READ pressedElevation WRITE setPressedElevation NOTIFY pressedElevationChanged FINAL)
    Q_PROPERTY(qreal focusedElevation READ focusedElevation WRITE setFocusedElevation NOTIFY focusedElevationChanged FINAL)
    Q_PROPERTY(qreal hoveredElevation READ hoveredElevation WRITE setHoveredElevation NOTIFY hoveredElevationChanged FINAL)
    Q_PROPERTY(qreal draggedElevation READ draggedElevation WRITE setDraggedElevation NOTIFY draggedElevationChanged FINAL)
    Q_PROPERTY(qreal disabledElevation READ disabledElevation WRITE setDisabledElevation NOTIFY disabledElevationChanged FINAL)

  public:
    explicit CardElevation(QObject *parent = nullptr);
    qreal defaultElevation() const { return m_defaultElevation.get(); }
    void setDefaultElevation(qreal value);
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
    Q_INVOKABLE qreal resolve(bool interactive, bool enabled, bool hovered, bool focused, bool pressed, bool dragged) const;
    Q_INVOKABLE CardElevation *copy(const QVariantMap &overrides = {}) const;

  signals:
    void defaultElevationChanged();
    void pressedElevationChanged();
    void focusedElevationChanged();
    void hoveredElevationChanged();
    void draggedElevationChanged();
    void disabledElevationChanged();

  private:
    void refresh();
    style::Value<qreal> m_defaultElevation;
    style::Value<qreal> m_pressedElevation;
    style::Value<qreal> m_focusedElevation;
    style::Value<qreal> m_hoveredElevation;
    style::Value<qreal> m_draggedElevation;
    style::Value<qreal> m_disabledElevation;
};

} // namespace md3e
