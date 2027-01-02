#include "FieldEditor.h"

#include <QAbstractTextDocumentLayout>
#include <QAccessible>
#include <QClipboard>
#include <QCursor>
#include <QGuiApplication>
#include <QInputMethod>
#include <QKeyEvent>
#include <QPainter>
#include <QStyleHints>
#include <QTextBlock>
#include <QTextLayout>

namespace md3e {

class FieldCaret final : public QQuickPaintedItem {
  public:
    explicit FieldCaret(QQuickItem *parent) : QQuickPaintedItem(parent)
    {
        setVisible(false);
        setObjectName(QStringLiteral("fieldCaret"));
    }
    void paint(QPainter *painter) override { painter->fillRect(boundingRect(), color); }
    QColor color;
};

FieldEditor::FieldEditor(QQuickItem *parent)
    : QQuickPaintedItem(parent), m_cursor(&m_document), m_caret(new FieldCaret(this))
{
    setObjectName(QStringLiteral("fieldEditor"));
    setAcceptedMouseButtons(Qt::LeftButton);
    setCursor(Qt::IBeamCursor);
    setFocusPolicy(Qt::StrongFocus);
    setFlag(ItemAcceptsInputMethod);
    m_document.setDocumentMargin(0);
    connect(&m_blink, &QTimer::timeout, this, [this] { m_caret->setVisible(!m_caret->isVisible()); });
    connect(this, &QQuickItem::activeFocusChanged, this, &FieldEditor::restartBlink);
    connect(this, &QQuickItem::visibleChanged, this, &FieldEditor::restartBlink);
    reflow();
}

FieldEditor::~FieldEditor()
{
    disconnect(this, nullptr, this, nullptr);
}

void FieldEditor::configure(const QFont &style, bool single, bool rtl, bool readOnly, int hints, qreal cursorWidth)
{
    if (m_readOnly != readOnly || m_hints != hints) {
        if (readOnly)
            commitPreedit();
        m_readOnly = readOnly;
        m_hints = hints;
        setFlag(ItemAcceptsInputMethod, !readOnly);
        if (hasActiveFocus())
            QGuiApplication::inputMethod()->update(Qt::ImEnabled | Qt::ImHints | Qt::ImReadOnly);
        restartBlink();
        emit optionsChanged();
    }
    const bool fontChange = style != font();
    const bool changeMode = m_single != single;
    if (!fontChange && !changeMode && rtl == m_rtl && m_cursorWidth == cursorWidth)
        return;
    if (changeMode)
        commitPreedit();
    m_single = single;
    m_rtl = rtl;
    m_cursorWidth = cursorWidth;
    m_scrollX = 0;
    QTextOption option;
    option.setAlignment((rtl ? Qt::AlignRight : Qt::AlignLeft) | Qt::AlignAbsolute);
    option.setWrapMode(single ? QTextOption::NoWrap : QTextOption::WrapAtWordBoundaryOrAnywhere);
    m_document.setDefaultTextOption(option);
    if (fontChange) {
        m_document.setDefaultFont(style);
        emit fontChanged();
    }
    if (changeMode)
        setDocumentText();
    reflow();
}

void FieldEditor::setColors(QColor ink, QColor caret, QColor selection, QColor selectedInk)
{
    if (m_caret->color != caret) {
        m_caret->color = caret;
        m_caret->update();
    }
    if (m_ink == ink && m_selection == selection && m_selectedInk == selectedInk)
        return;
    m_ink = ink;
    m_selection = selection;
    m_selectedInk = selectedInk;
    drawDocument();
    emit colorChanged();
}

void FieldEditor::setDocumentText()
{
    const int position = qMin(length(), cursorPosition());
    QString displayed = m_text;
    if (m_single)
        displayed.replace(u'\n', u' ');
    m_document.setPlainText(displayed);
    m_cursor = QTextCursor(&m_document);
    m_cursor.setPosition(position);
}

void FieldEditor::setText(const QString &value)
{
    if (value == m_text)
        return;
    clearPreedit();
    m_text = value;
    m_text.replace(QStringLiteral("\r\n"), QStringLiteral("\n")).replace(u'\r', u'\n');
    setDocumentText();
    reflow();
    emit textChanged();
}

void FieldEditor::resetEditingSession()
{
    // Equal text in a different model is not the same editing session.
    m_document.clearUndoRedoStacks();
    if (composing()) {
        clearPreedit();
        reflow();
    }
    if (m_cursor.hasSelection())
        deselect();
}

void FieldEditor::replace(const QString &text)
{
    if (m_readOnly)
        return;
    commitPreedit();
    QString inserted = text;
    if (m_single)
        inserted.replace(u'\n', u' ').replace(u'\r', u' ');
    m_cursor.insertText(inserted);
    edited();
}

void FieldEditor::edited()
{
    const auto next = m_document.toPlainText();
    const bool changed = next != m_text;
    m_text = next;
    reflow();
    if (changed) {
        emit textChanged();
        emit textEdited();
    }
}

void FieldEditor::select(int start, int end)
{
    if (start < 0 || end < 0 || start > length() || end > length())
        return;
    commitPreedit();
    m_cursor.setPosition(start);
    m_cursor.setPosition(end, QTextCursor::KeepAnchor);
    syncCursor();
}

void FieldEditor::selectAll() { select(0, length()); }
void FieldEditor::deselect() { setCursorPosition(cursorPosition()); }
void FieldEditor::setCursorPosition(int position) { select(position, position); }

void FieldEditor::copy()
{
    if (m_cursor.hasSelection())
        QGuiApplication::clipboard()->setText(selectedText());
}

void FieldEditor::cut()
{
    if (!m_readOnly && m_cursor.hasSelection()) {
        copy();
        m_cursor.removeSelectedText();
        edited();
    }
}

void FieldEditor::paste()
{
    const auto value = QGuiApplication::clipboard()->text();
    if (!value.isEmpty())
        replace(value);
}

void FieldEditor::undo()
{
    if (!m_readOnly) {
        commitPreedit();
        m_document.undo(&m_cursor);
        edited();
    }
}

void FieldEditor::redo()
{
    if (!m_readOnly) {
        commitPreedit();
        m_document.redo(&m_cursor);
        edited();
    }
}

void FieldEditor::geometryChange(const QRectF &geometry, const QRectF &old)
{
    QQuickPaintedItem::geometryChange(geometry, old);
    if (geometry.width() != old.width())
        reflow();
    else if (geometry.height() != old.height())
        syncCursor();
}

void FieldEditor::reflow()
{
    m_document.setTextWidth(qMax<qreal>(1, width() - m_cursorWidth));
    const qreal h = m_document.size().height();
    // The rich document layout counts paragraphs; line limits constrain
    // visual lines, including wrapping inside a single paragraph.
    int lines = 0;
    for (auto block = m_document.begin(); block.isValid(); block = block.next())
        lines += qMax(1, block.layout()->lineCount());
    if (lines != m_lines || h != implicitHeight()) {
        m_lines = lines;
        setImplicitHeight(h);
        emit layoutChanged();
    }
    syncCursor();
}

QPointF FieldEditor::origin() const
{
    return {-m_scrollX, m_single ? qMax<qreal>(0, (height() - contentHeight()) / 2) : 0};
}

QRectF FieldEditor::positionToRectangle(int position) const
{
    const auto block = m_document.findBlock(qBound(0, position, length()));
    if (!block.isValid())
        return {};
    const auto *layout = block.layout();
    int index = position - block.position();
    if (composing() && position == cursorPosition())
        index += m_preeditCursor;
    auto line = layout->lineForTextPosition(index);
    if (!line.isValid() && layout->lineCount())
        line = layout->lineAt(layout->lineCount() - 1);
    if (!line.isValid())
        return {};
    const QPointF point = layout->position() + origin() + QPointF(line.cursorToX(index), line.y());
    return {point, QSizeF(m_cursorWidth, line.height())};
}

int FieldEditor::positionAt(qreal x, qreal y) const
{
    const int index = m_document.documentLayout()->hitTest(QPointF(x, y) - origin(), Qt::FuzzyHit);
    return qBound(0, index, length());
}

void FieldEditor::syncCursor()
{
    m_cursorRect = positionToRectangle(cursorPosition());
    if (m_single && width() > m_cursorWidth) {
        const qreal overflow = qMax<qreal>(0, m_document.idealWidth() - width() + m_cursorWidth);
        m_scrollX += qMin<qreal>(0, m_cursorRect.left()) + qMax<qreal>(0, m_cursorRect.right() - width());
        m_scrollX = qBound(-overflow, m_scrollX, overflow);
        m_cursorRect = positionToRectangle(cursorPosition());
    }
    m_caret->setPosition(m_cursorRect.topLeft());
    m_caret->setSize(m_cursorRect.size());
    restartBlink();
    emit cursorChanged();
    if (hasActiveFocus())
        QGuiApplication::inputMethod()->update(Qt::ImQueryInput);
    drawDocument();
}

void FieldEditor::restartBlink()
{
    const bool show = hasActiveFocus() && !m_readOnly && isVisible() && !m_hidePreeditCursor;
    m_caret->setVisible(show);
    const int period = QGuiApplication::styleHints()->cursorFlashTime();
    if (show && period > 1)
        m_blink.start(period / 2);
    else
        m_blink.stop();
}

void FieldEditor::drawDocument()
{
    // Record layout on the UI thread. The render thread only replays drawing
    // commands, and cannot race QTextDocument or trigger cursor notifications.
    QAbstractTextDocumentLayout::PaintContext context;
    context.palette.setColor(QPalette::Text, m_ink);
    if (m_cursor.hasSelection()) {
        QAbstractTextDocumentLayout::Selection selection;
        selection.cursor = m_cursor;
        selection.format.setBackground(m_selection);
        selection.format.setForeground(m_selectedInk);
        context.selections.append(selection);
    }
    QPicture picture;
    QPainter painter(&picture);
    painter.translate(origin());
    m_document.documentLayout()->draw(&painter, context);
    painter.end();
    m_picture = picture;
    update();
}

void FieldEditor::paint(QPainter *painter)
{
    painter->drawPicture(0, 0, m_picture);
}

bool FieldEditor::event(QEvent *event)
{
    if (event->type() == QEvent::ShortcutOverride) {
        auto *key = static_cast<QKeyEvent *>(event);
        if (key->matches(QKeySequence::SelectAll) || key->matches(QKeySequence::Copy)
            || (!m_readOnly && (key->matches(QKeySequence::Cut) || key->matches(QKeySequence::Paste)
                               || key->matches(QKeySequence::Undo) || key->matches(QKeySequence::Redo)))) {
            event->accept();
            return true;
        }
    }
    return QQuickPaintedItem::event(event);
}

void FieldEditor::keyPressEvent(QKeyEvent *event)
{
    event->accept();
    if (event->matches(QKeySequence::SelectAll)) return selectAll();
    if (event->matches(QKeySequence::Copy)) return copy();
    if (event->matches(QKeySequence::Cut)) return cut();
    if (event->matches(QKeySequence::Paste)) return paste();
    if (event->matches(QKeySequence::Undo)) return undo();
    if (event->matches(QKeySequence::Redo)) return redo();
    const bool ctrl = event->modifiers().testFlag(Qt::ControlModifier);
    const bool shift = event->modifiers().testFlag(Qt::ShiftModifier);
    QTextCursor::MoveOperation move = QTextCursor::NoMove;
    switch (event->key()) {
    case Qt::Key_Left: move = ctrl ? QTextCursor::WordLeft : QTextCursor::Left; break;
    case Qt::Key_Right: move = ctrl ? QTextCursor::WordRight : QTextCursor::Right; break;
    case Qt::Key_Up: move = QTextCursor::Up; break;
    case Qt::Key_Down: move = QTextCursor::Down; break;
    case Qt::Key_Home: move = ctrl ? QTextCursor::Start : QTextCursor::StartOfLine; break;
    case Qt::Key_End: move = ctrl ? QTextCursor::End : QTextCursor::EndOfLine; break;
    case Qt::Key_Enter:
    case Qt::Key_Return:
        if (composing())
            commitPreedit();
        else if (m_single)
            emit accepted();
        else
            replace(QStringLiteral("\n"));
        return;
    case Qt::Key_Backspace:
    case Qt::Key_Delete:
        if (!m_readOnly) {
            commitPreedit();
            const bool before = event->key() == Qt::Key_Backspace;
            if (ctrl && !m_cursor.hasSelection())
                m_cursor.movePosition(before ? QTextCursor::PreviousWord : QTextCursor::NextWord, QTextCursor::KeepAnchor);
            if (before) m_cursor.deletePreviousChar();
            else m_cursor.deleteChar();
            edited();
        }
        return;
    default:
        if (!event->text().isEmpty() && event->text().front().unicode() >= 0x20
            && !event->modifiers().testFlag(Qt::MetaModifier) && (!ctrl || event->modifiers().testFlag(Qt::AltModifier)))
            replace(event->text());
        else
            event->ignore();
        return;
    }
    commitPreedit();
    m_cursor.movePosition(move, shift ? QTextCursor::KeepAnchor : QTextCursor::MoveAnchor);
    syncCursor();
}

QVariant FieldEditor::inputMethodQuery(Qt::InputMethodQuery query) const
{
    switch (query) {
    case Qt::ImEnabled: return isEnabled() && !readOnly();
    case Qt::ImReadOnly: return readOnly();
    case Qt::ImHints: return m_hints | (m_single ? 0 : int(Qt::ImhMultiLine));
    case Qt::ImCursorRectangle: return cursorRectangle();
    case Qt::ImAnchorRectangle: return positionToRectangle(m_cursor.anchor());
    case Qt::ImInputItemClipRectangle: return clipRect();
    case Qt::ImFont: return font();
    case Qt::ImCursorPosition:
    case Qt::ImAbsolutePosition: return cursorPosition();
    case Qt::ImAnchorPosition: return m_cursor.anchor();
    case Qt::ImSurroundingText: return m_text;
    case Qt::ImTextBeforeCursor: return m_text.left(cursorPosition());
    case Qt::ImTextAfterCursor: return m_text.mid(cursorPosition());
    case Qt::ImCurrentSelection: return selectedText();
    default: return QQuickPaintedItem::inputMethodQuery(query);
    }
}

void FieldEditor::clearPreedit()
{
    if (!composing())
        return;
    auto *layout = m_cursor.block().layout();
    layout->setPreeditArea(-1, {});
    layout->clearFormats();
    m_preedit.clear();
    m_preeditCursor = 0;
    m_hidePreeditCursor = false;
    m_document.markContentsDirty(m_cursor.block().position(), m_cursor.block().length());
    emit preeditChanged();
}

void FieldEditor::commitPreedit()
{
    if (composing()) {
        QGuiApplication::inputMethod()->commit();
        clearPreedit();
    }
}

void FieldEditor::inputMethodEvent(QInputMethodEvent *event)
{
    if (m_readOnly) {
        event->ignore();
        return;
    }
    clearPreedit();
    m_cursor.beginEditBlock();
    if (!event->commitString().isEmpty() || !event->preeditString().isEmpty() || event->replacementLength()) {
        m_cursor.removeSelectedText();
        const int start = qBound(0, cursorPosition() + event->replacementStart(), m_document.characterCount() - 1);
        m_cursor.setPosition(start);
        m_cursor.setPosition(qBound(0, start + event->replacementLength(), m_document.characterCount() - 1),
                             QTextCursor::KeepAnchor);
        m_cursor.insertText(event->commitString());
    }
    m_cursor.endEditBlock();
    m_preedit = event->preeditString();
    m_preeditCursor = int(m_preedit.size());
    QList<QTextLayout::FormatRange> ranges;
    for (const auto &attr : event->attributes()) {
        if (attr.type == QInputMethodEvent::Cursor) {
            m_preeditCursor = attr.start;
            m_hidePreeditCursor = !attr.length;
        } else if (attr.type == QInputMethodEvent::Selection) {
            m_cursor.setPosition(qBound(0, attr.start, m_document.characterCount() - 1));
            m_cursor.setPosition(qBound(0, attr.start + attr.length, m_document.characterCount() - 1), QTextCursor::KeepAnchor);
        } else if (attr.type == QInputMethodEvent::TextFormat) {
            ranges.append({m_cursor.positionInBlock() + attr.start, attr.length, attr.value.value<QTextFormat>().toCharFormat()});
        }
    }
    if (composing()) {
        const auto block = m_cursor.block();
        block.layout()->setPreeditArea(m_cursor.positionInBlock(), m_preedit);
        block.layout()->setFormats(ranges);
        m_document.markContentsDirty(block.position(), block.length());
        emit preeditChanged();
    }
    edited();
    event->accept();
}

void FieldEditor::focusInEvent(QFocusEvent *event)
{
    m_focusReason = event->reason();
    emit focusReasonChanged();
    QQuickPaintedItem::focusInEvent(event);
    syncCursor();
}

void FieldEditor::focusOutEvent(QFocusEvent *event)
{
    commitPreedit();
    QQuickPaintedItem::focusOutEvent(event);
    restartBlink();
}

void FieldEditor::mousePressEvent(QMouseEvent *event)
{
    forceActiveFocus(Qt::MouseFocusReason);
    commitPreedit();
    const int position = positionAt(event->position().x(), event->position().y());
    select(event->modifiers().testFlag(Qt::ShiftModifier) ? m_cursor.anchor() : position, position);
    if (!m_readOnly)
        QGuiApplication::inputMethod()->show();
    emit pointerPressed(true);
}

void FieldEditor::mouseDoubleClickEvent(QMouseEvent *event)
{
    mousePressEvent(event);
    m_cursor.select(QTextCursor::WordUnderCursor);
    syncCursor();
}

void FieldEditor::mouseMoveEvent(QMouseEvent *event)
{
    select(m_cursor.anchor(), positionAt(event->position().x(), event->position().y()));
}

void FieldEditor::mouseReleaseEvent(QMouseEvent *) { emit pointerPressed(false); }
void FieldEditor::mouseUngrabEvent() { emit pointerPressed(false); }

FieldViewport::FieldViewport(QQuickItem *parent) : QQuickItem(parent), m_editor(new FieldEditor(this))
{
    setObjectName(QStringLiteral("fieldViewport"));
    setClip(true);
    connect(m_editor, &FieldEditor::cursorChanged, this, &FieldViewport::reveal);
    connect(m_editor, &QQuickItem::activeFocusChanged, this, &FieldViewport::reveal);
}

FieldViewport::~FieldViewport()
{
    disconnect(m_editor, nullptr, this, nullptr);
}

void FieldViewport::resizeEditor(const QSizeF &viewport, bool single)
{
    // Styling and label motion also run layout. Only a changed viewport
    // constraint should override a manual scroll without cursor movement.
    const bool resized = size() != viewport;
    setSize(viewport);
    m_editor->setHeight(single ? height() : m_editor->contentHeight());
    scrollTo(contentY());
    if (resized)
        reveal();
}

void FieldViewport::scrollTo(qreal y)
{
    y = qBound<qreal>(0, y, qMax<qreal>(0, m_editor->height() - height()));
    if (contentY() != y) {
        m_editor->setY(-y);
        emit contentYChanged();
    }
}

void FieldViewport::reveal()
{
    if (!m_editor->hasActiveFocus() || height() <= 0)
        return;
    const QRectF rect = m_editor->cursorRectangle();
    if (rect.top() < contentY())
        scrollTo(rect.top());
    else if (rect.bottom() > contentY() + height())
        scrollTo(rect.bottom() - height());
}

void FieldViewport::wheelEvent(QWheelEvent *event)
{
    const qreal previous = contentY();
    const auto pixels = event->pixelDelta().y();
    scrollTo(previous - (pixels ? pixels : event->angleDelta().y() / 120.0 * m_editor->contentHeight()
                            / m_editor->lineCount() * QGuiApplication::styleHints()->wheelScrollLines()));
    event->setAccepted(previous != contentY());
}

} // namespace md3e
