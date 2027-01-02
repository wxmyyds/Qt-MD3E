#pragma once

#include <QJSValue>
#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class SelectableDates : public QObject {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QJSValue isSelectableDateFn READ isSelectableDateFn WRITE setIsSelectableDateFn NOTIFY isSelectableDateFnChanged FINAL)
    Q_PROPERTY(QJSValue isSelectableYearFn READ isSelectableYearFn WRITE setIsSelectableYearFn NOTIFY isSelectableYearFnChanged FINAL)

  public:
    explicit SelectableDates(QObject *parent = nullptr);

    QJSValue isSelectableDateFn() const { return m_dateFn; }
    void setIsSelectableDateFn(const QJSValue &value);
    QJSValue isSelectableYearFn() const { return m_yearFn; }
    void setIsSelectableYearFn(const QJSValue &value);

    Q_INVOKABLE virtual bool isSelectableDate(double utcTimeMillis) const;
    Q_INVOKABLE virtual bool isSelectableYear(int year) const;

  signals:
    void isSelectableDateFnChanged();
    void isSelectableYearFnChanged();

  private:
    bool test(const char *name, const QJSValue &callback, const QJSValue &argument) const;

    QJSValue m_dateFn{QJSValue::NullValue};
    QJSValue m_yearFn{QJSValue::NullValue};
};

} // namespace md3e
