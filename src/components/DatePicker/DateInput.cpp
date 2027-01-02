#include "DateInput.h"

#include "DateCalendar_p.h"
#include "../Checkbox/InkDrawing.h"
#include "../DatePickerState/DatePickerState.h"
#include "../DateRangePickerDefaults/DateRangePickerDefaults.h"
#include "../DateRangePickerState/DateRangePickerState.h"
#include "../OutlinedTextField/OutlinedTextField.h"
#include "../TextField/FieldDecoration.h"
#include "../TextField/FieldEditor.h"
#include "../TextFieldLineLimits/TextFieldLineLimits.h"

#include <QAccessible>
#include <QRegularExpression>
#include <QScopedValueRollback>

namespace md3e {

void DateDraft::setText(const QString &value)
{
    if (m_text == value) return;
    m_text = value;
    emit textChanged();
}

// Use the same editor, input method, colors, selection and outline as an
// OutlinedTextField. Its public component slots are for caller-supplied QML;
// the three built-in text items instead live directly in the native hosts.
class DateField final : public OutlinedTextField {
  public:
    DateField(DateInput *parent, DateCalendarBase *owner, const QString &label, bool last)
        : OutlinedTextField(), m_owner(owner), m_end(last), m_state(new DateDraft(this)),
          m_editor(findChild<FieldEditor *>()), m_border(findChild<FieldDecoration *>(QStringLiteral("fieldOutline"))),
          m_caption(findChild<FieldSlot *>(QStringLiteral("fieldLabel"))),
          m_label(content(m_caption)), m_hint(content(findChild<FieldSlot *>(QStringLiteral("fieldHint")))),
          m_helper(content(findChild<FieldSlot *>(QStringLiteral("fieldHelper"))))
    {
        // Establish the field focus scope before joining a live window.
        setParent(parent);
        setParentItem(parent);
        setObjectName(last ? QStringLiteral("dateEndField") : QStringLiteral("dateStartField"));
        setLineLimits(int(TextFieldLineLimits::SingleLine));
        setState(m_state);
        m_label->setText(label);
        m_hint->setText(QStringLiteral("YYYY-MM-DD"));
        m_helper->setText(m_hint->text());
        message::attached(this, "Accessible.ignored", true, owner);
        message::attached(m_editor, "Accessible.role", int(QAccessible::EditableText), owner);
        message::attached(m_editor, "Accessible.focusable", true, owner);
        message::attached(m_editor, "Accessible.editable", true, owner);
        message::attached(m_editor, "Accessible.name", label, owner);
        message::attached(m_editor, "Accessible.description", m_helper->text(), owner);
        connect(this, &FieldControl::layoutChanged, this, &DateField::arrangeLabel);
        connect(this, &FieldControl::isErrorChanged, this, &DateField::updateHelp);
        connect(&m_motion, &InkMotion::valueChanged, this, &DateField::arrangeLabel);
    }

    ~DateField() override { disconnect(this, nullptr, this, nullptr); }
    DateDraft *draft() const { return m_state; }
    void arrange(bool rtl, TextFieldColors *ink)
    {
        m_rtl = rtl;
        if (m_ink != ink) m_ink.set(m_owner, ink);
        setColors(ink);
        m_editor->configure(textStyle(), true, rtl, false, keyboardOptions(), message::metric("textField.cursorWidth"));
        setY(message::metric("textField.labelLineHeight") / 2);
        arrangeLabel();
    }
    void restore(const QDate &date)
    {
        m_restoring = true;
        m_state->setText(date.toString(QStringLiteral("yyyy-MM-dd")));
        setIsError(false);
        arrangeLabel();
        m_restoring = false;
    }

  private:
    static DateText *content(FieldSlot *slot)
    {
        auto *text = new DateText(slot);
        text->setColor(slot->contentColor());
        text->setElide(Qt::ElideRight);
        connect(slot, &ComponentSlot::contentColorChanged, text, [slot, text] { text->setColor(slot->contentColor()); });
        return text;
    }
    void updateHelp()
    {
        const QString help = isError() ? (m_end ? tr("Invalid range") : tr("Use YYYY-MM-DD")) : m_hint->text();
        m_helper->setText(help);
        message::attached(m_editor, "Accessible.description", help, m_owner);
        if (isError() && isVisible() && isEnabled()) {
            QAccessibleAnnouncementEvent announcement(m_editor, help);
            announcement.setPoliteness(QAccessible::AnnouncementPoliteness::Assertive);
            QAccessible::updateAccessibility(&announcement);
        }
    }
    void arrangeLabel()
    {
        if (m_arranging) return;
        QScopedValueRollback guard(m_arranging, true);
        const bool raised = m_editor->hasActiveFocus() || m_editor->length() || m_editor->composing();
        m_motion.move(raised ? 1. : 0., !m_restoring && isVisible() && window(), message::object("textField.spatialMotion"));
        const qreal progress = qBound<qreal>(0, m_motion.currentValue().toReal(), 1);
        const QFont small = message::style("textField.labelStyle")->font();
        QFont font = textStyle();
        font.setPixelSize(qRound(font.pixelSize() + (small.pixelSize() - font.pixelSize()) * progress));
        m_label->setFont(font);
        const qreal inset = message::metric("textField.horizontalPadding");
        const qreal w = qMin(m_label->implicitWidth(), qMax<qreal>(0, width() - 2 * inset));
        const qreal h = m_label->implicitHeight();
        const qreal x = m_rtl ? width() - inset - w : inset;
        m_caption->setProgress(progress);
        m_caption->setPosition({x, (m_border->height() * (1 - progress) - h) / 2});
        m_label->setSize({w, h});
        const qreal gap = message::metric("textField.cutoutPadding");
        const auto *path = static_cast<FieldPath *>(m_border->context());
        m_border->configure(path->size, path->corners, path->stroke, progress, x - gap, x + w + gap);
        m_hint->setFont(textStyle());
        m_hint->setOpacity(progress);
        m_helper->setFont(small);
        for (auto *text : {m_hint, m_helper}) {
            text->setSize(text->parentItem()->size());
            text->setHorizontalAlignment(m_rtl ? Qt::AlignRight : Qt::AlignLeft);
        }
    }
    DateCalendarBase *const m_owner;
    const bool m_end;
    DateDraft *const m_state;
    FieldEditor *const m_editor;
    FieldDecoration *const m_border;
    FieldSlot *const m_caption;
    DateText *const m_label;
    DateText *const m_hint;
    DateText *const m_helper;
    button::Reference<TextFieldColors> m_ink;
    InkMotion m_motion;
    bool m_rtl = false, m_restoring = false, m_arranging = false;
};

DateInput::DateInput(DateCalendarPrivate *calendar) : QQuickItem(calendar->root), m_calendar(calendar)
{
    setObjectName(QStringLiteral("dateInputBody"));
    m_fields[0] = new DateField(this, calendar->root, calendar->range ? DateRangePickerDefaults::startLabel() : tr("Date"), false);
    if (calendar->range)
        m_fields[1] = new DateField(this, calendar->root, DateRangePickerDefaults::endLabel(), true);
    for (int i = 0; i < (calendar->range ? 2 : 1); ++i)
        connect(m_fields[i]->draft(), &DateDraft::textChanged, this, [this, i] { edit(i); });
    restore();
}

void DateInput::restore()
{
    if (m_syncing || !m_calendar->input) return;
    QScopedValueRollback guard(m_syncing, true);
    m_edited = -1;
    m_fields[0]->restore(m_calendar->start);
    if (m_fields[1]) m_fields[1]->restore(m_calendar->end);
}

void DateInput::revalidate()
{
    if (m_edited >= 0) edit(m_edited);
}

void DateInput::edit(int changed)
{
    DateStateBase *state = m_calendar->state;
    if (m_syncing || !m_calendar->input || !state) return;
    m_edited = changed;
    QScopedValueRollback guard(m_syncing, true);
    static const QRegularExpression pattern(QStringLiteral(R"(^([0-9]{4})[-/.]([0-9]{1,2})[-/.]([0-9]{1,2})$)"));
    std::array<QDate, 2> dates;
    bool invalid[2]{};
    for (int i = 0; i < (m_calendar->range ? 2 : 1); ++i) {
        const auto text = m_fields[i]->draft()->text().trimmed();
        if (text.isEmpty()) continue;
        const auto match = pattern.match(text);
        if (match.hasMatch()) {
            const QDate date(match.captured(1).toInt(), match.captured(2).toInt(), match.captured(3).toInt());
            if (m_calendar->allowed(date)) dates[i] = date;
        }
        invalid[i] = !dates[i].isValid();
    }
    if (dates[0].isValid() && dates[1].isValid() && dates[0] > dates[1]) invalid[changed] = true;
    const auto value = [&](int i) {
        return !invalid[i] && dates[i].isValid() ? QVariant(DateCalendarPrivate::millis(dates[i])) : QVariant::fromValue(nullptr);
    };
    m_fields[0]->setIsError(invalid[0]);
    const auto start = value(0);
    if (m_calendar->range) {
        m_fields[1]->setIsError(invalid[1]);
        static_cast<DateRangePickerState *>(state)->setSelection(start, start.isNull() ? QVariant::fromValue(nullptr) : value(1));
    } else {
        static_cast<DatePickerState *>(state)->setSelectedDateMillis(start);
    }
}

void DateInput::arrange(qreal width)
{
    const bool range = m_calendar->range;
    const qreal column = range ? qMax<qreal>(0, (width - 12) / 2) : width;
    setSize({width, 100});
    for (int i = 0; i < (range ? 2 : 1); ++i) {
        auto *field = m_fields[i];
        if (!m_calendar->input && field->hasFocus()) field->setFocus(false);
        field->setWidth(column);
        field->setX(range && (bool(i) != m_calendar->rtl()) ? column + 12 : 0);
        field->arrange(m_calendar->rtl(), m_calendar->palette()->dateTextFieldColors());
    }
}

} // namespace md3e
