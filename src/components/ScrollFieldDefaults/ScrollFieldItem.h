#pragma once

#include "../Button/ButtonReference.h"
#include "../Checkbox/InkDrawing.h"
#include "../ScrollFieldColors/ScrollFieldColors.h"
#include <QLocale>

namespace md3e {

class ScrollFieldItem : public QQuickPaintedItem {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(int index READ index WRITE setIndex NOTIFY indexChanged REQUIRED FINAL)
    Q_PROPERTY(bool selected READ selected WRITE setSelected NOTIFY selectedChanged REQUIRED FINAL)
    Q_PROPERTY(bool itemEnabled READ itemEnabled WRITE setItemEnabled NOTIFY itemEnabledChanged FINAL)
    Q_PROPERTY(ScrollFieldColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(int minDigits READ minDigits WRITE setMinDigits NOTIFY minDigitsChanged FINAL)
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged FINAL)
    Q_PROPERTY(QFont font READ font NOTIFY fontChanged FINAL)
    Q_PROPERTY(QColor color READ color NOTIFY colorChanged FINAL)
    Q_PROPERTY(qreal emphasis READ emphasis NOTIFY emphasisChanged FINAL)
  public:
    explicit ScrollFieldItem(QQuickItem *parent = nullptr);
    int index() const { return m_index; }
    bool selected() const { return m_selected; }
    bool itemEnabled() const { return m_itemEnabled; }
    int minDigits() const { return m_digits; }
    QString text() const { return m_text; }
    QFont font() const { return m_font; }
    QColor color() const { return m_color; }
    qreal emphasis() const { return m_emphasis; }
    ScrollFieldColors *colors() const { return m_colors; }
    void setIndex(int index);
    void setSelected(bool selected);
    void setItemEnabled(bool enabled);
    void setMinDigits(int digits);
    void setColors(ScrollFieldColors *colors);
    void setText(const QString &text);
    void setLocale(const QLocale &locale);
    Q_INVOKABLE QString formatDigits(int value, int minimum) const;
    static QString digits(QLocale locale, int value, int minimum);
    static QFont numberFont(qreal emphasis);
    void paint(QPainter *painter) override;
  signals:
    void indexChanged();
    void selectedChanged();
    void itemEnabledChanged();
    void colorsChanged();
    void minDigitsChanged();
    void textChanged();
    void fontChanged();
    void colorChanged();
    void emphasisChanged();
  protected:
    void componentComplete() override;
  private slots:
    void refresh();
  private:
    void updateMetrics();
    void updateText();
    void updateColor();
    button::Reference<ScrollFieldColors> m_colors;
    QLocale m_locale;
    QString m_text;
    QFont m_font;
    QColor m_color;
    InkMotion m_scale, m_ink;
    qreal m_emphasis = 0;
    int m_index = 0, m_digits = 2;
    bool m_selected = false, m_itemEnabled = true, m_customText = false;
};

} // namespace md3e
