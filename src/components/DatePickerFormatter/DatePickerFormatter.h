#pragma once

#include <QLocale>
#include <QObject>
#include <QVariant>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class DatePickerFormatter : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit DatePickerFormatter(QObject *parent = nullptr);

    Q_INVOKABLE virtual QString formatMonthYear(const QVariant &monthMillis, const QLocale &locale = QLocale()) const;
    Q_INVOKABLE virtual QString formatDate(const QVariant &dateMillis, const QLocale &locale = QLocale(),
                                           bool forContentDescription = false) const;
};

} // namespace md3e
