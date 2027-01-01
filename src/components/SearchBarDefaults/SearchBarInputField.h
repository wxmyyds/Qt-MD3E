#pragma once

#include "../SearchBarState/SearchBarState.h"
#include "../TextField/FieldEditor.h"
#include "../TextFieldColors/TextFieldColors.h"
#include "../Badge/ComponentSlot.h"
#include "../Button/ButtonReference.h"

#include <array>

namespace md3e {

class StateLayer;
class RippleEffect;
class BarSurface;
namespace message { class Surface; }

class SearchBarInputField : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QObject *textFieldState READ textFieldState WRITE setTextFieldState NOTIFY textFieldStateChanged REQUIRED FINAL)
    Q_PROPERTY(SearchBarState *searchBarState READ searchBarState WRITE setSearchBarState NOTIFY searchBarStateChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *placeholder READ placeholder WRITE setPlaceholder NOTIFY placeholderChanged FINAL)
    Q_PROPERTY(QQmlComponent *leadingIcon READ leadingIcon WRITE setLeadingIcon NOTIFY leadingIconChanged FINAL)
    Q_PROPERTY(QQmlComponent *trailingIcon READ trailingIcon WRITE setTrailingIcon NOTIFY trailingIconChanged FINAL)
    Q_PROPERTY(QQmlComponent *prefix READ prefix WRITE setPrefix NOTIFY prefixChanged FINAL)
    Q_PROPERTY(QQmlComponent *suffix READ suffix WRITE setSuffix NOTIFY suffixChanged FINAL)
    Q_PROPERTY(QObject *interactionSource READ interactionSource WRITE setInteractionSource NOTIFY interactionSourceChanged FINAL)
    Q_PROPERTY(qreal shape READ shape WRITE setShape RESET resetShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(TextFieldColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(bool readOnly READ readOnly WRITE setReadOnly NOTIFY readOnlyChanged FINAL)
    Q_PROPERTY(bool hovered READ hovered NOTIFY hoveredChanged FINAL)
    Q_PROPERTY(Qt::InputMethodHints inputMethodHints READ inputMethodHints WRITE setInputMethodHints NOTIFY inputMethodHintsChanged FINAL)
    Q_PROPERTY(QFont font READ font WRITE setFont RESET resetFont NOTIFY fontChanged FINAL)
    Q_PROPERTY(QColor color READ color NOTIFY colorChanged FINAL)
    Q_PROPERTY(QColor selectionColor READ selectionColor NOTIFY colorChanged FINAL)
    Q_PROPERTY(QColor selectedTextColor READ selectedTextColor NOTIFY colorChanged FINAL)
    Q_PROPERTY(QColor placeholderTextColor READ placeholderTextColor NOTIFY placeholderTextColorChanged FINAL)
    Q_PROPERTY(qreal leftPadding READ leftPadding NOTIFY paddingChanged FINAL)
    Q_PROPERTY(qreal rightPadding READ rightPadding NOTIFY paddingChanged FINAL)
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged FINAL)
    Q_PROPERTY(int length READ length NOTIFY textChanged FINAL)
    Q_PROPERTY(int cursorPosition READ cursorPosition WRITE setCursorPosition NOTIFY cursorPositionChanged FINAL)
    Q_PROPERTY(int selectionStart READ selectionStart NOTIFY cursorPositionChanged FINAL)
    Q_PROPERTY(int selectionEnd READ selectionEnd NOTIFY cursorPositionChanged FINAL)
    Q_PROPERTY(QString selectedText READ selectedText NOTIFY cursorPositionChanged FINAL)
    Q_PROPERTY(QRectF cursorRectangle READ cursorRectangle NOTIFY cursorPositionChanged FINAL)
    Q_PROPERTY(QString preeditText READ preeditText NOTIFY preeditTextChanged FINAL)
    Q_PROPERTY(bool inputMethodComposing READ inputMethodComposing NOTIFY preeditTextChanged FINAL)
    Q_PROPERTY(Qt::FocusReason focusReason READ focusReason NOTIFY focusReasonChanged FINAL)

  public:
    explicit SearchBarInputField(QQuickItem *parent = nullptr);
    ~SearchBarInputField() override;
    QObject *textFieldState() const { return m_model; }
    void setTextFieldState(QObject *state);
    SearchBarState *searchBarState() const { return m_state; }
    void setSearchBarState(SearchBarState *state);
    QQmlComponent *placeholder() const { return m_sources[Hint]; }
    void setPlaceholder(QQmlComponent *value) { setSlot(Hint, value); }
    QQmlComponent *leadingIcon() const { return m_sources[Leading]; }
    void setLeadingIcon(QQmlComponent *value) { setSlot(Leading, value); }
    QQmlComponent *trailingIcon() const { return m_sources[Trailing]; }
    void setTrailingIcon(QQmlComponent *value) { setSlot(Trailing, value); }
    QQmlComponent *prefix() const { return m_sources[Before]; }
    void setPrefix(QQmlComponent *value) { setSlot(Before, value); }
    QQmlComponent *suffix() const { return m_sources[After]; }
    void setSuffix(QQmlComponent *value) { setSlot(After, value); }
    QObject *interactionSource() const { return m_interaction; }
    void setInteractionSource(QObject *source);
    qreal shape() const { return m_shape; }
    void setShape(qreal value);
    void resetShape();
    TextFieldColors *colors() const { return m_colors; }
    void setColors(TextFieldColors *colors);
    bool readOnly() const { return m_readOnly; }
    void setReadOnly(bool value);
    bool hovered() const { return m_hover; }
    Qt::InputMethodHints inputMethodHints() const { return m_hints; }
    void setInputMethodHints(Qt::InputMethodHints hints);
    QFont font() const { return m_editor->font(); }
    void setFont(const QFont &value);
    void resetFont();
    QColor color() const { return m_editor->color(); }
    QColor selectionColor() const { return m_editor->selectionColor(); }
    QColor selectedTextColor() const { return m_editor->selectedTextColor(); }
    QColor placeholderTextColor() const { return m_placeholder; }
    qreal leftPadding() const { return m_left; }
    qreal rightPadding() const { return m_right; }
    QString text() const { return m_editor->text(); }
    void setText(const QString &value) { m_editor->setText(value); }
    int length() const { return m_editor->length(); }
    int cursorPosition() const { return m_editor->cursorPosition(); }
    void setCursorPosition(int value) { m_editor->setCursorPosition(value); }
    int selectionStart() const { return m_editor->selectionStart(); }
    int selectionEnd() const { return m_editor->selectionEnd(); }
    QString selectedText() const { return m_editor->selectedText(); }
    QRectF cursorRectangle() const { return m_editor->cursorRectangle().translated(m_editor->position()); }
    QString preeditText() const { return m_editor->preeditText(); }
    bool inputMethodComposing() const { return m_editor->composing(); }
    Qt::FocusReason focusReason() const { return m_reason; }
    Q_INVOKABLE void select(int start, int end) { m_editor->select(start, end); }
    Q_INVOKABLE void selectAll() { m_editor->selectAll(); }
    Q_INVOKABLE void deselect() { m_editor->deselect(); }
    Q_INVOKABLE void undo() { m_editor->undo(); }
    Q_INVOKABLE void redo() { m_editor->redo(); }
    Q_INVOKABLE void copy() { m_editor->copy(); }
    Q_INVOKABLE void cut() { m_editor->cut(); }
    Q_INVOKABLE void paste() { m_editor->paste(); }
    Q_INVOKABLE int positionAt(qreal x, qreal y) const { return m_editor->positionAt(x - m_left, y); }
    Q_INVOKABLE QRectF positionToRectangle(int value) const { return m_editor->positionToRectangle(value).translated(m_editor->position()); }
    QVariant inputMethodQuery(Qt::InputMethodQuery query) const override;

  signals:
    void search(const QString &query);
    void textFieldStateChanged();
    void searchBarStateChanged();
    void placeholderChanged();
    void leadingIconChanged();
    void trailingIconChanged();
    void prefixChanged();
    void suffixChanged();
    void interactionSourceChanged();
    void shapeChanged();
    void colorsChanged();
    void readOnlyChanged();
    void hoveredChanged();
    void inputMethodHintsChanged();
    void fontChanged();
    void colorChanged();
    void placeholderTextColorChanged();
    void paddingChanged();
    void textChanged();
    void textEdited();
    void accepted();
    void cursorPositionChanged();
    void preeditTextChanged();
    void focusReasonChanged();

  protected:
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;
    bool event(QEvent *event) override;
    void keyPressEvent(QKeyEvent *event) override;
    void inputMethodEvent(QInputMethodEvent *event) override;
    void focusInEvent(QFocusEvent *event) override;
    void focusOutEvent(QFocusEvent *event) override;
    void mousePressEvent(QMouseEvent *event) override;
    void mouseMoveEvent(QMouseEvent *event) override;
    void mouseReleaseEvent(QMouseEvent *event) override;
    void mouseDoubleClickEvent(QMouseEvent *event) override;
    void mouseUngrabEvent() override;
    void hoverEnterEvent(QHoverEvent *) override;
    void hoverLeaveEvent(QHoverEvent *) override;

  private slots:
    void readModel();
    void refresh();
    void refreshMirror();
    void expand();
    void updateName();

  private:
    enum Slot { Leading, Before, Hint, After, Trailing, Count };
    bool expanded() const { return m_state && m_state->present(); }
    void setSlot(Slot slot, QQmlComponent *component);
    void slotLoaded(Slot slot);
    void layout();
    void syncFeedback();
    void syncInteraction();
    void restoreInteraction();
    void syncCursor();
    void setReason(Qt::FocusReason reason);
    void setHover(bool hover);
    StateLayer *const m_layer;
    RippleEffect *const m_ripple;
    message::Surface *const m_focus;
    FieldEditor *const m_editor;
    BarSurface *const m_cursor;
    QTimer m_blink;
    button::Reference<QObject> m_model, m_interaction;
    button::Reference<SearchBarState> m_state;
    button::Reference<TextFieldColors> m_colors;
    QMetaObject::Connection m_modelDestroyed, m_interactionDestroyed;
    QPointer<QQuickItem> m_hint;
    std::array<ComponentSlot *, Count> m_slots;
    std::array<QPointer<QQmlComponent>, Count> m_sources;
    std::array<QMetaObject::Connection, Count> m_destroyed;
    std::array<bool, Count> m_tint{};
    std::array<QVariant, 3> m_previous;
    QColor m_placeholder;
    QFont m_font;
    Qt::InputMethodHints m_hints = Qt::ImhNone;
    Qt::FocusReason m_reason = Qt::OtherFocusReason;
    qreal m_shape = 0, m_left = 0, m_right = 0;
    int m_anchor = 0;
    bool m_customShape = false, m_customFont = false, m_readOnly = false, m_hover = false;
    bool m_pressed = false, m_rtl = false, m_claimed = false, m_inLayout = false;
    bool m_hidePreeditCursor = false;
    QString m_name;
};

} // namespace md3e
