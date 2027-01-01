#pragma once

#include "../DatePickerColors/DatePickerColors.h"
#include "../DatePickerFormatter/DatePickerFormatter.h"
#include "../DatePickerState/DateStateBase.h"

#include <QQmlComponent>
#include <QQuickItem>
#include <memory>

namespace md3e {

class DateCalendarPrivate;

class DateCalendarBase : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(DatePickerFormatter *dateFormatter READ dateFormatter WRITE setDateFormatter NOTIFY dateFormatterChanged FINAL)
    Q_PROPERTY(DatePickerColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(QQmlComponent *title READ title WRITE setTitle NOTIFY titleChanged FINAL)
    Q_PROPERTY(QQmlComponent *headline READ headline WRITE setHeadline NOTIFY headlineChanged FINAL)
    Q_PROPERTY(bool showModeToggle READ showModeToggle WRITE setShowModeToggle NOTIFY showModeToggleChanged FINAL)
    Q_PROPERTY(bool _yearMode READ yearMode NOTIFY yearModeChanged FINAL)
    Q_PROPERTY(bool _inputMode READ inputMode NOTIFY inputModeChanged FINAL)
    Q_PROPERTY(int _firstYear READ firstYear NOTIFY calendarChanged FINAL)
    Q_PROPERTY(int _lastYear READ lastYear NOTIFY calendarChanged FINAL)
    Q_PROPERTY(int _displayedYear READ displayedYear NOTIFY calendarChanged FINAL)
    Q_PROPERTY(int _displayedMonth0 READ displayedMonth0 NOTIFY calendarChanged FINAL)

  public:
    ~DateCalendarBase() override;
    DatePickerFormatter *dateFormatter() const;
    void setDateFormatter(DatePickerFormatter *value);
    DatePickerColors *colors() const;
    void setColors(DatePickerColors *value);
    QQmlComponent *title() const;
    void setTitle(QQmlComponent *value);
    QQmlComponent *headline() const;
    void setHeadline(QQmlComponent *value);
    bool showModeToggle() const;
    void setShowModeToggle(bool value);

  signals:
    void dateFormatterChanged();
    void colorsChanged();
    void titleChanged();
    void headlineChanged();
    void showModeToggleChanged();
    void calendarChanged();
    void inputModeChanged();
    void yearModeChanged();

  protected:
    explicit DateCalendarBase(bool range, QQuickItem *parent);
    DateStateBase *calendarState() const;
    void setCalendarState(DateStateBase *state);
    void classBegin() override;
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &previous) override;
    void keyPressEvent(QKeyEvent *event) override;

  private:
    bool yearMode() const;
    bool inputMode() const;
    int firstYear() const;
    int lastYear() const;
    int displayedYear() const;
    int displayedMonth0() const;
    std::unique_ptr<DateCalendarPrivate> d;
};

} // namespace md3e
