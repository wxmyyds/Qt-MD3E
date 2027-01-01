#pragma once

#include "../Snackbar/SnackbarText.h"

namespace md3e {

// Expose the same text metrics to ButtonRow and the menu's native Slot. A
// wrapped menu label must keep its *unconstrained* preferred width as it wraps.
class ButtonGroupLabel final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged)
    Q_PROPERTY(QColor color READ color WRITE setColor)
    Q_PROPERTY(QFont font READ font WRITE setFont)
    Q_PROPERTY(qreal lineHeight READ lineHeight WRITE setLineHeight)
    Q_PROPERTY(QString lineHeightMode READ lineHeightMode CONSTANT)
    Q_PROPERTY(int lineCount READ lineCount NOTIFY lineCountChanged)
    Q_PROPERTY(int wrapMode READ wrapMode CONSTANT)

  public:
    explicit ButtonGroupLabel(bool wrap);
    QString text() const { return m_text->text(); }
    void setText(const QString &text) { m_text->setText(text); }
    QColor color() const { return m_text->color(); }
    void setColor(const QColor &color) { m_text->setColor(color); }
    QFont font() const { return m_text->font(); }
    void setFont(const QFont &font) { m_text->setTypography(font, m_lineHeight); }
    qreal lineHeight() const { return m_lineHeight; }
    void setLineHeight(qreal height);
    QString lineHeightMode() const { return QStringLiteral("FixedHeight"); }
    int lineCount() const { return m_text->lineCount(); }
    int wrapMode() const { return m_wrap ? QTextOption::WrapAtWordBoundaryOrAnywhere : QTextOption::NoWrap; }
    void setMirrored(bool rtl) { m_text->setMirrored(rtl); }

  signals:
    void textChanged();
    void lineCountChanged();

  private:
    void measure();
    SnackbarText *const m_text;
    const bool m_wrap;
    qreal m_lineHeight = 0;
};

} // namespace md3e
