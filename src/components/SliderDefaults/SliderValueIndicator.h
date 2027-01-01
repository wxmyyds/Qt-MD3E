#pragma once

#include <QQuickPaintedItem>
#include <QVariantAnimation>

namespace md3e {

class SliderValueIndicator : public QQuickPaintedItem {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged FINAL)
    Q_PROPERTY(bool shown READ shown WRITE setShown NOTIFY shownChanged FINAL)
    Q_PROPERTY(QColor color READ color NOTIFY colorChanged FINAL)
    Q_PROPERTY(qreal radius READ radius NOTIFY heightChanged FINAL)

  public:
    explicit SliderValueIndicator(QQuickItem *parent = nullptr);
    QString text() const { return m_text; }
    void setText(const QString &text);
    bool shown() const { return m_shown; }
    void setShown(bool shown);
    QColor color() const { return m_background; }
    qreal radius() const { return height() / 2; }
    void paint(QPainter *painter) override;

  signals:
    void textChanged();
    void shownChanged();
    void colorChanged();

  private:
    void refresh();
    void apply(qreal fraction);
    QString m_text;
    bool m_shown = false;
    QFont m_font;
    QColor m_background, m_foreground;
    QVariantAnimation m_motion;
};

} // namespace md3e
