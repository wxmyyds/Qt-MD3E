#pragma once

#include "../Style/StyleValues.h"
#include "../TimePickerDisplayMode/TimePickerDisplayMode.h"

#include <QQuickPaintedItem>

namespace md3e {

class TimePickerDialogTitle : public QQuickPaintedItem {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(int displayMode READ displayMode WRITE setDisplayMode NOTIFY displayModeChanged FINAL)
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged FINAL)
    Q_PROPERTY(QColor color READ color WRITE setColor NOTIFY colorChanged FINAL)
    Q_PROPERTY(QFont font READ font WRITE setFont NOTIFY fontChanged FINAL)

  public:
    explicit TimePickerDialogTitle(QQuickItem *parent = nullptr);
    int displayMode() const { return m_displayMode; }
    void setDisplayMode(int mode);
    QString text() const { return m_text.get(); }
    void setText(const QString &value);
    QColor color() const { return m_color.get(); }
    void setColor(const QColor &value);
    QFont font() const { return m_font.get(); }
    void setFont(const QFont &value);
    void paint(QPainter *painter) override;

  signals:
    void displayModeChanged();
    void textChanged();
    void colorChanged();
    void fontChanged();

  protected:
    void componentComplete() override;
    bool event(QEvent *event) override;

  private:
    void refresh();
    void updateText();
    void measure();
    int m_displayMode = TimePickerDisplayMode::Picker;
    style::Value<QString> m_text;
    style::Value<QColor> m_color;
    style::Value<QFont> m_font;
};

} // namespace md3e
