#pragma once

#include <QQuickItem>
#include <array>

namespace md3e {

class DateCalendarPrivate;
class DateField;

class DateDraft final : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged)
  public:
    using QObject::QObject;
    QString text() const { return m_text; }
    void setText(const QString &value);
  signals:
    void textChanged();
  private:
    QString m_text;
};

class DateInput final : public QQuickItem {
    Q_OBJECT
  public:
    explicit DateInput(DateCalendarPrivate *calendar);
    void restore();
    void revalidate();
    void arrange(qreal width);
  private:
    void edit(int changed);
    DateCalendarPrivate *const m_calendar;
    std::array<DateField *, 2> m_fields{};
    int m_edited = -1;
    bool m_syncing = false;
};

} // namespace md3e
