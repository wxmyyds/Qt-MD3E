#pragma once

#include "../Button/ButtonReference.h"
#include "../DatePickerFormatter/DatePickerFormatter.h"
#include "../DisplayMode/DisplayMode.h"
#include "../Style/StyleValues.h"

#include <QFont>
#include <QQuickPaintedItem>

namespace md3e {

class TypeStyle;

namespace calendar {
QString formatDate(DatePickerFormatter *formatter, const QVariant &date, const QLocale &locale, bool verbose);
QString formatMonth(DatePickerFormatter *formatter, const QVariant &date, const QLocale &locale);
} // namespace calendar

// A single line is used for the two headers, weekday names, day numbers and
// the month labels. Painting consumes only values resolved on the GUI thread.
class DateText : public QQuickPaintedItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged FINAL)
    Q_PROPERTY(QColor color READ color WRITE setColor NOTIFY colorChanged FINAL)
    Q_PROPERTY(QFont font READ font WRITE setFont NOTIFY fontChanged FINAL)
    Q_PROPERTY(int elide READ elide WRITE setElide NOTIFY elideChanged FINAL)
    Q_PROPERTY(int horizontalAlignment READ horizontalAlignment WRITE setHorizontalAlignment NOTIFY alignmentChanged FINAL)
    Q_PROPERTY(int verticalAlignment READ verticalAlignment WRITE setVerticalAlignment NOTIFY alignmentChanged FINAL)

  public:
    explicit DateText(QQuickItem *parent = nullptr);
    QString text() const { return m_text.get(); }
    void setText(const QString &value);
    QColor color() const { return m_color.get(); }
    void setColor(const QColor &value);
    QFont font() const { return m_font.get(); }
    void setFont(const QFont &value);
    int elide() const { return m_elide; }
    void setElide(int mode);
    int horizontalAlignment() const { return m_hAlign; }
    void setHorizontalAlignment(int alignment);
    int verticalAlignment() const { return m_vAlign; }
    void setVerticalAlignment(int alignment);
    void paint(QPainter *painter) override;

  signals:
    void textChanged();
    void colorChanged();
    void fontChanged();
    void elideChanged();
    void alignmentChanged();

  protected:
    void defaultText(const QString &value);
    void defaultStyle(TypeStyle *style);

  private:
    void measure();
    style::Value<QString> m_text;
    style::Value<QColor> m_color;
    style::Value<QFont> m_font;
    int m_elide = Qt::ElideNone;
    int m_hAlign = Qt::AlignLeft;
    int m_vAlign = Qt::AlignVCenter;
};

class DateHeaderText : public DateText {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(int displayMode READ displayMode WRITE setDisplayMode NOTIFY displayModeChanged FINAL)

  public:
    int displayMode() const { return m_mode; }
    void setDisplayMode(int value);
    void expose(QObject *owner);

  signals:
    void displayModeChanged();

  protected:
    DateHeaderText(TypeStyle *style, QQuickItem *parent);
    void componentComplete() override;
    bool event(QEvent *event) override;
    virtual void refreshText() = 0;
    virtual QString description() const { return text(); }

  private:
    int m_mode = DisplayMode::Picker;
};

class DateHeadline : public DateHeaderText {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(DatePickerFormatter *dateFormatter READ dateFormatter WRITE setDateFormatter NOTIFY dateFormatterChanged FINAL)
    Q_PROPERTY(QVariant locale READ locale WRITE setLocale NOTIFY localeChanged FINAL)

  public:
    DatePickerFormatter *dateFormatter() const { return m_formatter; }
    void setDateFormatter(DatePickerFormatter *value);
    QVariant locale() const { return m_locale; }
    void setLocale(const QVariant &value);

  signals:
    void dateFormatterChanged();
    void localeChanged();

  protected:
    DateHeadline(TypeStyle *style, QQuickItem *parent);
    QString formatted(const QVariant &millis, const QString &empty, bool verbose) const;
    Q_SLOT void refreshText() override;
    QString description() const override { return compose(true); }
    virtual QString compose(bool verbose) const = 0;

  private:
    button::Reference<DatePickerFormatter> m_formatter;
    QVariant m_locale = QVariant::fromValue(QLocale());
};

} // namespace md3e
