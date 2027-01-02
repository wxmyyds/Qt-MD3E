#pragma once

#include <QQuickPaintedItem>
#include <QTextLayout>

namespace md3e {

// Render the plain text supplied by SnackbarVisuals. Width is constrained for
// the message, while the action and tooltip report their natural label width.
class SnackbarText final : public QQuickPaintedItem {
    Q_OBJECT
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged FINAL)
    Q_PROPERTY(QColor color READ color WRITE setColor NOTIFY colorChanged FINAL)
    Q_PROPERTY(QFont font READ font NOTIFY fontChanged FINAL)
    Q_PROPERTY(int lineCount READ lineCount NOTIFY lineCountChanged FINAL)

  public:
    explicit SnackbarText(bool wrap, QQuickItem *parent = nullptr);

    void paint(QPainter *painter) override;
    QString text() const { return m_text; }
    void setText(const QString &text);
    QColor color() const { return m_color; }
    void setColor(const QColor &color);
    QFont font() const { return m_layout.font(); }
    int lineCount() const { return m_layout.lineCount(); }
    void setTypography(const QFont &font, qreal lineHeight);
    void setMirrored(bool mirrored);

  signals:
    void textChanged();
    void colorChanged();
    void fontChanged();
    void lineCountChanged();

  protected:
    void geometryChange(const QRectF &geometry, const QRectF &previous) override;

  private:
    void relayout();

    QTextLayout m_layout;
    QString m_text;
    QColor m_color;
    qreal m_lineHeight = 0;
    const bool m_wrap;
    bool m_mirrored = false;
};

} // namespace md3e
