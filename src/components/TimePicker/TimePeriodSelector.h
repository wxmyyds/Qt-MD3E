#pragma once

#include "../Button/ButtonInput.h"
#include "../Button/ButtonDrawing.h"
#include <QQuickPaintedItem>

namespace md3e {

class InkRect;
class TimePickerState;
class TypeStyle;

QString timeDigits(int value);
QFont timeFont(TypeStyle *style, int pixels = 0, QFont::Weight weight = QFont::Normal);

class TimeLabel final : public QQuickPaintedItem {
    Q_OBJECT
    Q_PROPERTY(QString text READ text NOTIFY changed)
    Q_PROPERTY(QColor color READ color NOTIFY changed)
    Q_PROPERTY(QFont font READ font NOTIFY changed)
  public:
    explicit TimeLabel(QQuickItem *parent);
    QString text() const { return m_text; }
    QColor color() const { return m_color; }
    QFont font() const { return m_font; }
    void format(const QString &text, const QFont &font, QColor color);
    void setColor(QColor color);
    void paint(QPainter *painter) override;
  signals:
    void changed();
  private:
    QString m_text;
    QFont m_font;
    QColor m_color;
};

class TimeButton final : public ButtonInput {
    Q_OBJECT
    Q_PROPERTY(QString text READ text NOTIFY textChanged)
    Q_PROPERTY(bool selected READ selected NOTIFY selectedChanged)
    Q_PROPERTY(QQuickItem *contentItem READ contentItem CONSTANT)
  public:
    TimeButton(QQuickItem *parent, const QString &name);
    void bind(QQmlContext *context);
    QString text() const { return m_label->text(); }
    bool selected() const { return m_selected; }
    QQuickItem *contentItem() const { return m_label; }
    void configure(const QString &label, const QString &name, QFont font, bool selected,
                   QColor fill, QColor ink, const button::Corners &corners, bool animate);
  signals:
    void textChanged();
    void selectedChanged();
  private:
    void applyCorners(qreal progress);
    TimeLabel *const m_label;
    QVariantAnimation m_morph;
    button::Corners m_from{}, m_target{};
    bool m_selected = false;
};

class TimePeriodSelector final : public QQuickItem {
    Q_OBJECT
  public:
    explicit TimePeriodSelector(QQuickItem *parent);
    void bind(QQmlContext *context);
    void configure(TimePickerState *state, QObject *colors, bool horizontal, qreal height,
                   qreal selectedRadius, qreal unselectedRadius, bool animate);
  private:
    InkRect *const m_frame;
    TimeButton *const m_am;
    InkRect *const m_line;
    TimeButton *const m_pm;
    QPointer<TimePickerState> m_state;
};

} // namespace md3e
