#include "TimeInput.h"
#include "../Badge/ComponentSlot.h"
#include "../Checkbox/InkDrawing.h"
#include "../TextField/FieldEditor.h"
#include "../TimePicker/TimePeriodSelector.h"
#include "../TimePickerSelectionMode/TimePickerSelectionMode.h"
#include "../TooltipBox/MessageItems.h"

#include <QAccessible>
#include <QClipboard>
#include <QCursor>
#include <QFontMetricsF>
#include <QGuiApplication>
#include <QInputMethod>
#include <QKeyEvent>
#include <QScopedValueRollback>

namespace md3e {
namespace {
bool digitsOnly(const QString &text)
{
    return std::all_of(text.cbegin(), text.cend(), [](QChar c) { return c >= u'0' && c <= u'9'; });
}
}

// Reuse the text field's document, selection, caret, IME and undo stack. The
// wider background handles clicks and drags in the margins of the centered run.
class TimeDigit final : public InkRect {
  public:
    TimeDigit(TimeInput *owner, bool hour)
        : InkRect(owner, hour ? QStringLiteral("timeHourField") : QStringLiteral("timeMinuteField")),
          m_owner(owner), m_hour(hour), m_editor(new FieldEditor(this)), m_caption(new TimeLabel(this))
    {
        setSize({96, 72});
        setCursor(Qt::IBeamCursor);
        setAcceptedMouseButtons(Qt::LeftButton);
        m_editor->setObjectName(hour ? QStringLiteral("timeInputHour") : QStringLiteral("timeInputMinute"));
        m_editor->setHeight(height());
        m_editor->installEventFilter(this);
        m_caption->setY(height() + 6);
        connect(m_editor, &FieldEditor::textChanged, this, &TimeDigit::center);
        connect(m_editor, &FieldEditor::preeditChanged, this, &TimeDigit::center);
        connect(m_editor, &FieldEditor::textEdited, this, &TimeDigit::edited);
        connect(m_editor, &FieldEditor::activeFocusChanged, this, [this] {
            if (m_editor->hasActiveFocus()) {
                if (auto *state = m_owner->state())
                    state->setSelection(m_hour ? TimePickerSelectionMode::Hour : TimePickerSelectionMode::Minute);
            } else {
                normalize();
                m_editor->deselect();
            }
            m_owner->refresh();
        });
    }

    void detach() { disconnect(m_editor, nullptr, this, nullptr); }

    void configure(TimeInputColors *colors, qreal radius)
    {
        auto *state = m_owner->state();
        const bool invalid = state && !(m_hour ? state->isHourInputValid() : state->isMinuteInputValid());
        const bool focused = m_editor->hasActiveFocus();
        auto *palette = message::palette();
        auto *type = Typography::instance();
        const auto caption = m_hour ? QCoreApplication::translate("TimeInput", "Hour")
                                    : QCoreApplication::translate("TimeInput", "Minute");
        setRadius(qMin(height() / 2, radius));
        setColor(invalid ? palette->errorContainer() : colors->containerColor());
        border()->set(invalid || focused ? 2 : 0, invalid ? palette->error() : palette->primary());
        m_caption->format(caption, timeFont(type->bodySmall()), invalid ? palette->error() : palette->onSurfaceVariant());
        m_editor->configure(timeFont(type->displayMedium(), 45), true, false, false, Qt::ImhDigitsOnly, 1);
        const QColor ink = invalid ? palette->onErrorContainer() : focused ? palette->primary() : colors->contentColor();
        m_editor->setColors(ink, ink, palette->primaryContainer(), palette->onPrimaryContainer());
        message::attached(m_editor, "Accessible.role", int(QAccessible::EditableText), m_owner);
        message::attached(m_editor, "Accessible.name", caption, m_owner);
        message::attached(m_editor, "Accessible.editable", true, m_owner);
        const int value = displayValue(state, invalid);
        if (m_state != state || m_value != value || m_first) {
            m_state = state;
            m_value = value;
            m_first = false;
            if (!m_editing) normalize();
        }
        center();
    }

  protected:
    bool eventFilter(QObject *object, QEvent *event) override
    {
        if (object != m_editor) return false;
        // Keep rejected keystrokes out of the document and its undo history.
        const int available = 2 - m_editor->length() + m_editor->selectionEnd() - m_editor->selectionStart();
        if (event->type() == QEvent::KeyPress) {
            auto *key = static_cast<QKeyEvent *>(event);
            if (key->matches(QKeySequence::Paste)) {
                const auto value = QGuiApplication::clipboard()->text().left(available);
                if (!value.isEmpty() && digitsOnly(value)) {
                    QInputMethodEvent paste;
                    paste.setCommitString(value);
                    QCoreApplication::sendEvent(m_editor, &paste);
                }
                return true;
            }
            const QString text = key->text();
            if (!(key->modifiers() & (Qt::ControlModifier | Qt::MetaModifier)) && !text.isEmpty()
                && text.front() >= u' ' && (text.size() > available || !digitsOnly(text)))
                return true;
        } else if (event->type() == QEvent::InputMethod) {
            auto *input = static_cast<QInputMethodEvent *>(event);
            const auto text = input->commitString().left(qBound(0, available + input->replacementLength(), 2));
            if (!digitsOnly(text)) return true;
            if (text != input->commitString()) {
                if (text.isEmpty()) return true;
                input->setCommitString(text, input->replacementStart(), input->replacementLength());
            }
        }
        return false;
    }

    void mousePressEvent(QMouseEvent *event) override
    {
        m_editor->forceActiveFocus(Qt::MouseFocusReason);
        const int position = event->position().x() < width() / 2 ? 0 : m_editor->length();
        m_anchor = event->modifiers().testFlag(Qt::ShiftModifier) ? m_editor->cursorPosition() : position;
        m_editor->select(m_anchor, position);
        QGuiApplication::inputMethod()->show();
    }

    void mouseMoveEvent(QMouseEvent *event) override
    {
        m_editor->select(m_anchor, m_editor->positionAt(event->position().x() - m_editor->x(), event->position().y()));
    }

    void mouseDoubleClickEvent(QMouseEvent *event) override
    {
        mousePressEvent(event);
        m_editor->selectAll();
    }

  private:
    int displayValue(TimePickerState *state, bool invalid) const
    {
        if (!state) return 0;
        if (!m_hour) return state->minuteInput();
        if (state->is24hour()) return state->hourInput();
        if (invalid) return state->hourInput() - (state->isPm() && state->hourInput() >= 12 ? 12 : 0);
        return (state->hourInput() + 11) % 12 + 1;
    }

    void center()
    {
        const auto run = m_editor->text() + m_editor->preeditText();
        const qreal w = qMin(width(), QFontMetricsF(m_editor->font()).horizontalAdvance(run) + 1);
        m_editor->setWidth(w);
        m_editor->setX((width() - w) / 2);
    }

    void normalize()
    {
        m_accepted = timeDigits(m_value).left(2);
        m_editor->setText(m_accepted);
    }

    void edited()
    {
        const auto text = m_editor->text();
        if (!digitsOnly(text) || text.size() > 2) {
            m_editor->setText(m_accepted);
            return;
        }
        m_accepted = text;
        auto *state = m_owner->state();
        if (!state || m_editor->composing()) return;
        const int n = text.toInt();
        const bool halfDay = !state->is24hour();
        {
            // The state publishes both the draft and the committed time. Keep
            // the first typed digit intact through these synchronous signals.
            QScopedValueRollback guard(m_editing, true);
            if (m_hour)
                state->setHourInput(halfDay ? (n == 12 ? 0 : n) + (state->isPm() ? 12 : 0) : n);
            else
                state->setMinuteInput(n);
        }
        if (m_hour && m_owner->state() == state && state->isHourInputValid()
            && (text.size() == 2 || (halfDay && n >= 2 && n <= 9))) {
            auto *minute = m_owner->m_minutes->m_editor;
            minute->forceActiveFocus(Qt::TabFocusReason);
            minute->selectAll();
        }
    }

    TimeInput *const m_owner;
    const bool m_hour;
    FieldEditor *const m_editor;
    TimeLabel *const m_caption;
    QPointer<TimePickerState> m_state;
    QString m_accepted;
    int m_value = 0, m_anchor = 0;
    bool m_first = true, m_editing = false;
};

TimeInput::TimeInput(QQuickItem *parent)
    : TimeFieldControl(true, parent), m_hours(new TimeDigit(this, true)), m_minutes(new TimeDigit(this, false))
{
    m_period->stackAfter(m_minutes);
    m_slot->stackAfter(m_period);
    refresh();
}

TimeInput::~TimeInput()
{
    m_hours->detach();
    m_minutes->detach();
}

void TimeInput::arrange()
{
    auto *palette = static_cast<TimeInputColors *>(effectiveColors());
    const qreal w = m_hours->width(), h = m_hours->height();
    preparePeriod(false, h);
    const qreal fields = 2 * w + 24;
    const qreal slotX = fields + (is12h() ? 12 + m_period->width() : 0);
    const qreal rowWidth = slotX + m_slot->width();
    const qreal rowHeight = qMax(h, m_slot->height());
    setImplicitSize(rowWidth, rowHeight + 22);
    m_hours->setX(rowX(rowWidth, 0, w));
    m_minutes->setX(rowX(rowWidth, w + 24, w));
    m_hours->configure(palette, fieldRadius());
    m_minutes->configure(palette, fieldRadius());
    m_colon->setSize({24, h});
    m_colon->setX(rowX(rowWidth, w, 24));
    m_colon->format(QStringLiteral(":"), timeFont(Typography::instance()->displayMedium(), 45), palette->contentColor());
    m_period->setX(rowX(rowWidth, fields + 12, m_period->width()));
    m_slot->setPosition({rowX(rowWidth, slotX, m_slot->width()), rowHeight - m_slot->height()});
}

} // namespace md3e
