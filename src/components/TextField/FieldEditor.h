#pragma once

#include <QPicture>
#include <QQuickPaintedItem>
#include <QTextCursor>
#include <QTextDocument>
#include <QTimer>

namespace md3e {

class FieldCaret;

// Plain text editor shared by both field variants. All editing operations,
// including preedit replacement and undo, use the same document and cursor.
class FieldEditor final : public QQuickPaintedItem {
    Q_OBJECT
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged)
    Q_PROPERTY(int length READ length NOTIFY textChanged)
    Q_PROPERTY(int cursorPosition READ cursorPosition WRITE setCursorPosition NOTIFY cursorChanged)
    Q_PROPERTY(int selectionStart READ selectionStart NOTIFY cursorChanged)
    Q_PROPERTY(int selectionEnd READ selectionEnd NOTIFY cursorChanged)
    Q_PROPERTY(QString selectedText READ selectedText NOTIFY cursorChanged)
    Q_PROPERTY(QRectF cursorRectangle READ cursorRectangle NOTIFY cursorChanged)
    Q_PROPERTY(QString preeditText READ preeditText NOTIFY preeditChanged)
    Q_PROPERTY(bool inputMethodComposing READ composing NOTIFY preeditChanged)
    Q_PROPERTY(bool readOnly READ readOnly NOTIFY optionsChanged)
    Q_PROPERTY(int inputMethodHints READ hints NOTIFY optionsChanged)
    Q_PROPERTY(Qt::FocusReason focusReason READ focusReason NOTIFY focusReasonChanged)
    Q_PROPERTY(QFont font READ font NOTIFY fontChanged)
    Q_PROPERTY(QColor color READ color NOTIFY colorChanged)
    Q_PROPERTY(QColor selectionColor READ selectionColor NOTIFY colorChanged)
    Q_PROPERTY(QColor selectedTextColor READ selectedTextColor NOTIFY colorChanged)
    Q_PROPERTY(qreal contentHeight READ contentHeight NOTIFY layoutChanged)
    Q_PROPERTY(int lineCount READ lineCount NOTIFY layoutChanged)

  public:
    explicit FieldEditor(QQuickItem *parent);
    ~FieldEditor() override;
    QString text() const { return m_text; }
    void setText(const QString &text);
    void resetEditingSession();
    int length() const { return int(m_text.size()); }
    int cursorPosition() const { return m_cursor.position(); }
    void setCursorPosition(int position);
    int selectionStart() const { return m_cursor.selectionStart(); }
    int selectionEnd() const { return m_cursor.selectionEnd(); }
    QString selectedText() const { return m_text.mid(selectionStart(), selectionEnd() - selectionStart()); }
    QRectF cursorRectangle() const { return m_cursorRect; }
    QString preeditText() const { return m_preedit; }
    bool composing() const { return !m_preedit.isEmpty(); }
    bool readOnly() const { return m_readOnly; }
    int hints() const { return m_hints; }
    Qt::FocusReason focusReason() const { return m_focusReason; }
    QFont font() const { return m_document.defaultFont(); }
    QColor color() const { return m_ink; }
    QColor selectionColor() const { return m_selection; }
    QColor selectedTextColor() const { return m_selectedInk; }
    qreal contentHeight() const { return implicitHeight(); }
    int lineCount() const { return m_lines; }
    void configure(const QFont &font, bool single, bool rtl, bool readOnly, int hints, qreal cursorWidth);
    void setColors(QColor ink, QColor caret, QColor selection, QColor selectedInk);
    void paint(QPainter *painter) override;
    QVariant inputMethodQuery(Qt::InputMethodQuery query) const override;
    Q_INVOKABLE QRectF positionToRectangle(int position) const;
    Q_INVOKABLE int positionAt(qreal x, qreal y) const;
    Q_INVOKABLE void select(int start, int end);
    Q_INVOKABLE void selectAll();
    Q_INVOKABLE void deselect();
    Q_INVOKABLE void undo();
    Q_INVOKABLE void redo();
    Q_INVOKABLE void copy();
    Q_INVOKABLE void cut();
    Q_INVOKABLE void paste();

  signals:
    void textChanged();
    void textEdited();
    void preeditChanged();
    void cursorChanged();
    void layoutChanged();
    void fontChanged();
    void colorChanged();
    void optionsChanged();
    void focusReasonChanged();
    void accepted();
    void pointerPressed(bool active);

  protected:
    bool event(QEvent *event) override;
    void geometryChange(const QRectF &geometry, const QRectF &old) override;
    void keyPressEvent(QKeyEvent *event) override;
    void inputMethodEvent(QInputMethodEvent *event) override;
    void focusInEvent(QFocusEvent *event) override;
    void focusOutEvent(QFocusEvent *event) override;
    void mousePressEvent(QMouseEvent *event) override;
    void mouseDoubleClickEvent(QMouseEvent *event) override;
    void mouseMoveEvent(QMouseEvent *event) override;
    void mouseReleaseEvent(QMouseEvent *event) override;
    void mouseUngrabEvent() override;

  private:
    void replace(const QString &text);
    void edited();
    void reflow();
    void syncCursor();
    void drawDocument();
    void commitPreedit();
    void clearPreedit();
    void restartBlink();
    void setDocumentText();
    QPointF origin() const;
    QTextDocument m_document;
    QTextCursor m_cursor;
    QRectF m_cursorRect;
    QString m_text, m_preedit;
    QPicture m_picture;
    QTimer m_blink;
    FieldCaret *const m_caret;
    bool m_readOnly = false, m_single = false, m_rtl = false, m_hidePreeditCursor = false;
    int m_lines = 1, m_preeditCursor = 0, m_hints = 0;
    qreal m_scrollX = 0, m_cursorWidth = 0;
    Qt::FocusReason m_focusReason = Qt::OtherFocusReason;
    QColor m_ink, m_selection, m_selectedInk;
};

class FieldViewport final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(qreal contentY READ contentY WRITE scrollTo NOTIFY contentYChanged)
  public:
    explicit FieldViewport(QQuickItem *parent);
    ~FieldViewport() override;
    FieldEditor *editor() const { return m_editor; }
    qreal contentY() const { return -m_editor->y(); }
    void resizeEditor(const QSizeF &viewport, bool single);
    void scrollTo(qreal y);
    void reveal();
  signals:
    void contentYChanged();
  protected:
    void wheelEvent(QWheelEvent *event) override;
  private:
    FieldEditor *const m_editor;
};

} // namespace md3e
