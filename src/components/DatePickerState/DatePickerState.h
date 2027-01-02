#pragma once

#include "DateStateBase.h"

namespace md3e {

class DatePickerState : public DateStateBase {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QVariant initialSelectedDateMillis READ initialSelectedDateMillis WRITE setInitialSelectedDateMillis NOTIFY initialSelectedDateMillisChanged FINAL)
    Q_PROPERTY(QVariant selectedDateMillis READ selectedDateMillis WRITE setSelectedDateMillis NOTIFY selectedDateMillisChanged FINAL)

  public:
    explicit DatePickerState(QObject *parent = nullptr);

    QVariant initialSelectedDateMillis() const { return m_initialSelectedDateMillis; }
    void setInitialSelectedDateMillis(const QVariant &value);
    QVariant selectedDateMillis() const { return m_selectedDateMillis; }
    void setSelectedDateMillis(const QVariant &value);
    QVariant selectionStart() const override { return selectedDateMillis(); }

  signals:
    void initialSelectedDateMillisChanged();
    void selectedDateMillisChanged();

  protected:
    void componentComplete() override;

  private:
    QVariant m_initialSelectedDateMillis;
    QVariant m_selectedDateMillis = QVariant::fromValue(nullptr);
};

} // namespace md3e
