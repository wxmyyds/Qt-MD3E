#pragma once

#include "../DatePickerDefaults/DateText.h"

namespace md3e {

class DateRangePickerDefaults : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
  public:
    using QObject::QObject;
  private:
    friend class DateInput;
    friend class DateRangePickerTitle;
    friend class DateRangePickerHeadline;
    static QString title();
    static QString startLabel();
    static QString endLabel();
};

class DateRangePickerTitle : public DateHeaderText {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit DateRangePickerTitle(QQuickItem *parent = nullptr);
  private:
    void refreshText() override;
};

class DateRangePickerHeadline : public DateHeadline {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QVariant selectedStartDateMillis READ selectedStartDateMillis WRITE setSelectedStartDateMillis NOTIFY selectedStartDateMillisChanged FINAL)
    Q_PROPERTY(QVariant selectedEndDateMillis READ selectedEndDateMillis WRITE setSelectedEndDateMillis NOTIFY selectedEndDateMillisChanged FINAL)

  public:
    explicit DateRangePickerHeadline(QQuickItem *parent = nullptr);
    QVariant selectedStartDateMillis() const { return m_start; }
    void setSelectedStartDateMillis(const QVariant &value);
    QVariant selectedEndDateMillis() const { return m_end; }
    void setSelectedEndDateMillis(const QVariant &value);

  signals:
    void selectedStartDateMillisChanged();
    void selectedEndDateMillisChanged();

  private:
    QString compose(bool verbose) const override;
    QVariant m_start = QVariant::fromValue(nullptr);
    QVariant m_end = QVariant::fromValue(nullptr);
};

} // namespace md3e
