#pragma once

#include <QMap>
#include <QQuickItem>

namespace md3e {

namespace message { class Viewport; }
class CalendarCell;
class DateCalendarPrivate;
class HorizontalDivider;

// The viewport owns grabbing, fling and bounds. Only visible month blocks or
// year rows own controls; the index stores heights rather than hidden items.
class CalendarList final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(qreal contentY READ contentY WRITE setContentY NOTIFY contentYChanged)
    Q_PROPERTY(qreal contentHeight READ contentHeight NOTIFY extentChanged)
    Q_PROPERTY(bool moving READ moving NOTIFY movingChanged)
    Q_PROPERTY(int count READ count NOTIFY extentChanged)

  public:
    explicit CalendarList(DateCalendarPrivate *calendar);
    ~CalendarList() override;
    void sync(QSizeF size, bool active);
    CalendarCell *locate(const QDate &date);
    int count() const { return m_count; }
    qreal contentY() const;
    qreal contentHeight() const;
    bool moving() const;
    void setContentY(qreal value);
    Q_INVOKABLE int indexAt(qreal x, qreal y) const;
    Q_INVOKABLE QQuickItem *itemAt(qreal x, qreal y) const;
    Q_INVOKABLE QQuickItem *itemAtIndex(int index) const;
    Q_INVOKABLE void positionViewAtIndex(int index, int mode);

  signals:
    void contentYChanged();
    void extentChanged();
    void movingChanged();

  private:
    qreal top(int index) const;
    int indexOf(const QDate &date) const;
    void measure();
    void populate(bool refresh);
    void scrolled();
    DateCalendarPrivate *const m_calendar;
    message::Viewport *const m_view;
    HorizontalDivider *const m_divider;
    QMap<int, QQuickItem *> m_items;
    QList<qreal> m_offsets;
    int m_count = 0, m_first = 0, m_weekStart = 0;
    qreal m_cell = 0;
    bool m_syncing = false, m_publishing = false;
    QDate m_month;
};

} // namespace md3e
