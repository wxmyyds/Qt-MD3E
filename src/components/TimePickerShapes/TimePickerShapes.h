#pragma once

#include "../Style/StyleValues.h"

namespace md3e {

class TimePickerShapes : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal timeFieldShape READ timeFieldShape WRITE setTimeFieldShape NOTIFY timeFieldShapeChanged FINAL)
    Q_PROPERTY(qreal periodSelectorShape READ periodSelectorShape WRITE setPeriodSelectorShape NOTIFY periodSelectorShapeChanged FINAL)

  public:
    explicit TimePickerShapes(QObject *parent = nullptr);
    qreal timeFieldShape() const { return m_timeFieldShape.get(); }
    void setTimeFieldShape(qreal value);
    qreal periodSelectorShape() const { return m_periodSelectorShape.get(); }
    void setPeriodSelectorShape(qreal value);
    Q_INVOKABLE TimePickerShapes *copy(const QVariantMap &overrides = {}) const;

  signals:
    void timeFieldShapeChanged();
    void periodSelectorShapeChanged();

  private:
    void refresh();
    style::Value<qreal> m_timeFieldShape;
    style::Value<qreal> m_periodSelectorShape;
};

} // namespace md3e
