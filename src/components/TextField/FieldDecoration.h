#pragma once

#include "../Badge/ComponentSlot.h"
#include "../Button/ButtonDrawing.h"

#include <QQuickPaintedItem>

namespace md3e {

class FieldSlot final : public ComponentSlot {
    Q_OBJECT
    Q_PROPERTY(qreal progress READ progress NOTIFY progressChanged)
    Q_PROPERTY(qreal labelMinimizedProgress READ progress NOTIFY progressChanged)
    Q_PROPERTY(qreal reveal READ progress NOTIFY progressChanged)
    Q_PROPERTY(QFont style READ style NOTIFY styleChanged)
  public:
    using ComponentSlot::ComponentSlot;
    void setProgress(qreal value);
    qreal progress() const { return m_progress; }
    QFont style() const { return m_style; }
    void applyStyle(const QFont &font);
    void applyColor(QColor color);
    bool isText() const;
    bool interactive() const;
  signals:
    void progressChanged();
    void styleChanged();
  private:
    QFont m_style;
    qreal m_progress = 0;
};

class FieldPath final : public QObject {
  public:
    using QObject::QObject;
    QPainterPath path;
    qreal stroke = 0, progress = 0, start = 0, end = 0;
    button::Corners corners{};
    QSizeF size;
};

class FieldDecoration final : public QQuickPaintedItem {
    Q_OBJECT
    Q_PROPERTY(QColor color READ color NOTIFY colorChanged)
    Q_PROPERTY(QColor strokeColor READ color NOTIFY colorChanged)
    Q_PROPERTY(qreal cutProgress READ cutProgress NOTIFY pathChanged)
    Q_PROPERTY(qreal cutStart READ cutStart NOTIFY pathChanged)
    Q_PROPERTY(qreal cutEnd READ cutEnd NOTIFY pathChanged)
    Q_PROPERTY(QObject *context READ context CONSTANT)
  public:
    explicit FieldDecoration(QQuickItem *parent);
    QColor color() const { return m_color; }
    void setColor(QColor color);
    qreal cutProgress() const { return m_path.progress; }
    qreal cutStart() const { return m_path.start; }
    qreal cutEnd() const { return m_path.end; }
    QObject *context() { return &m_path; }
    void configure(const QSizeF &size, button::Corners corners = {}, qreal stroke = 0,
                   qreal progress = 0, qreal start = 0, qreal end = 0);
    void paint(QPainter *painter) override;
  signals:
    void pathChanged();
    void colorChanged();
  private:
    FieldPath m_path{this};
    QColor m_color;
};

} // namespace md3e
