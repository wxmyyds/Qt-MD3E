#pragma once

#include "../SelectableDates/SelectableDates.h"

#include <QQmlParserStatus>
#include <QVariant>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class DateStateBase : public QObject, public QQmlParserStatus {
    Q_OBJECT
    Q_INTERFACES(QQmlParserStatus)

    Q_PROPERTY(QVariant initialDisplayedMonthMillis READ initialDisplayedMonthMillis WRITE setInitialDisplayedMonthMillis NOTIFY initialDisplayedMonthMillisChanged FINAL)
    Q_PROPERTY(int initialDisplayMode READ initialDisplayMode WRITE setInitialDisplayMode NOTIFY initialDisplayModeChanged FINAL)
    Q_PROPERTY(int displayMode READ displayMode WRITE setDisplayMode NOTIFY displayModeChanged FINAL)
    Q_PROPERTY(qreal displayedMonthMillis READ displayedMonthMillis WRITE setDisplayedMonthMillis NOTIFY displayedMonthMillisChanged FINAL)
    Q_PROPERTY(QVariant yearRange READ yearRange WRITE setYearRange NOTIFY yearRangeChanged FINAL)
    Q_PROPERTY(SelectableDates *selectableDates READ selectableDates WRITE setSelectableDates NOTIFY selectableDatesChanged FINAL)
    Q_PROPERTY(QVariant locale READ locale WRITE setLocale NOTIFY localeChanged FINAL)
    Q_PROPERTY(QVariant _selectionStart READ selectionStart NOTIFY selectionStartChanged FINAL)

  public:
    QVariant initialDisplayedMonthMillis() const { return m_initialDisplayedMonthMillis; }
    void setInitialDisplayedMonthMillis(const QVariant &value);
    int initialDisplayMode() const { return m_initialDisplayMode; }
    void setInitialDisplayMode(int value);
    int displayMode() const { return m_displayMode; }
    void setDisplayMode(int value);
    qreal displayedMonthMillis() const { return m_displayedMonthMillis; }
    void setDisplayedMonthMillis(qreal value);
    QVariant yearRange() const { return m_yearRange; }
    void setYearRange(const QVariant &value);
    SelectableDates *selectableDates() const { return m_selectableDates; }
    void setSelectableDates(SelectableDates *value);
    QVariant locale() const { return m_locale; }
    void setLocale(const QVariant &value);
    virtual QVariant selectionStart() const = 0;

  signals:
    void initialDisplayedMonthMillisChanged();
    void initialDisplayModeChanged();
    void displayModeChanged();
    void displayedMonthMillisChanged();
    void yearRangeChanged();
    void selectableDatesChanged();
    void localeChanged();
    void selectionStartChanged();

  protected:
    explicit DateStateBase(QObject *parent);
    void classBegin() override { m_initialized = false; }
    void componentComplete() override;
    static QVariant normalizedDay(const QVariant &value);

  private:
    void updateDisplayMode(int value);
    void showMonth(const QVariant &millis);

    QVariant m_initialDisplayedMonthMillis;
    int m_initialDisplayMode = 0; // DisplayMode.Picker
    int m_displayMode = 0;
    qreal m_displayedMonthMillis;
    QVariant m_yearRange;
    SelectableDates *m_selectableDates = nullptr;
    QMetaObject::Connection m_selectableDatesDestroyed;
    QVariant m_locale;
    bool m_initialized = false;
    bool m_explicitDisplayMode = false;
};

} // namespace md3e
