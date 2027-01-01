#pragma once

#include "DateText.h"
#include "../DatePickerColors/DatePickerColors.h"
#include "../SelectableDates/SelectableDates.h"

namespace md3e {

class DatePickerDefaults : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal tonalElevation READ tonalElevation CONSTANT FINAL)
    Q_PROPERTY(qreal shape READ shape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(QVariant yearRange READ yearRange CONSTANT FINAL)
    Q_PROPERTY(SelectableDates *allDates READ allDates CONSTANT FINAL)

  public:
    explicit DatePickerDefaults(QObject *parent = nullptr);
    qreal tonalElevation() const { return 0; }
    qreal shape() const { return m_shape; }
    QVariant yearRange() const;
    SelectableDates *allDates() const { return m_allDates; }
    Q_INVOKABLE DatePickerColors *colors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE DatePickerFormatter *dateFormatter() const;

  signals:
    void shapeChanged();

  private:
    SelectableDates *const m_allDates;
    qreal m_shape;
};

class DatePickerTitle : public DateHeaderText {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit DatePickerTitle(QQuickItem *parent = nullptr);
  private:
    void refreshText() override;
};

class DatePickerHeadline : public DateHeadline {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QVariant selectedDateMillis READ selectedDateMillis WRITE setSelectedDateMillis NOTIFY selectedDateMillisChanged FINAL)

  public:
    explicit DatePickerHeadline(QQuickItem *parent = nullptr);
    QVariant selectedDateMillis() const { return m_date; }
    void setSelectedDateMillis(const QVariant &value);

  signals:
    void selectedDateMillisChanged();

  private:
    QString compose(bool verbose) const override;
    QVariant m_date = QVariant::fromValue(nullptr);
};

} // namespace md3e
