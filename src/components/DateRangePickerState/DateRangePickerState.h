#pragma once

#include "../DatePickerState/DateStateBase.h"

namespace md3e {

class DateRangePickerState : public DateStateBase {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QVariant initialSelectedStartDateMillis READ initialSelectedStartDateMillis WRITE setInitialSelectedStartDateMillis NOTIFY initialSelectedStartDateMillisChanged FINAL)
    Q_PROPERTY(QVariant initialSelectedEndDateMillis READ initialSelectedEndDateMillis WRITE setInitialSelectedEndDateMillis NOTIFY initialSelectedEndDateMillisChanged FINAL)
    Q_PROPERTY(QVariant selectedStartDateMillis READ selectedStartDateMillis WRITE setSelectedStartDateMillis NOTIFY selectedStartDateMillisChanged FINAL)
    Q_PROPERTY(QVariant selectedEndDateMillis READ selectedEndDateMillis WRITE setSelectedEndDateMillis NOTIFY selectedEndDateMillisChanged FINAL)

  public:
    explicit DateRangePickerState(QObject *parent = nullptr);

    QVariant initialSelectedStartDateMillis() const { return m_initialSelectedStartDateMillis; }
    void setInitialSelectedStartDateMillis(const QVariant &value);
    QVariant initialSelectedEndDateMillis() const { return m_initialSelectedEndDateMillis; }
    void setInitialSelectedEndDateMillis(const QVariant &value);
    QVariant selectedStartDateMillis() const { return m_selectedStartDateMillis; }
    void setSelectedStartDateMillis(const QVariant &value);
    QVariant selectedEndDateMillis() const { return m_selectedEndDateMillis; }
    void setSelectedEndDateMillis(const QVariant &value);
    QVariant selectionStart() const override { return selectedStartDateMillis(); }

    Q_INVOKABLE void setSelection(const QVariant &startDateMillis, const QVariant &endDateMillis);

  signals:
    void initialSelectedStartDateMillisChanged();
    void initialSelectedEndDateMillisChanged();
    void selectedStartDateMillisChanged();
    void selectedEndDateMillisChanged();

  protected:
    void componentComplete() override;

  private:
    void updateSelection(const QVariant &start, const QVariant &end);

    QVariant m_initialSelectedStartDateMillis;
    QVariant m_initialSelectedEndDateMillis;
    QVariant m_selectedStartDateMillis = QVariant::fromValue(nullptr);
    QVariant m_selectedEndDateMillis = QVariant::fromValue(nullptr);
};

} // namespace md3e
