#include "DateText.h"

#include "../TooltipBox/MessageItems.h"
#include "Typography.h"

#include <QAccessible>
#include <optional>
#include <QPainter>
#include <QQmlContext>

namespace md3e {
namespace calendar {

// A QML subclass can override a public formatter method. QML methods do
// not participate in C++ virtual dispatch. Call only an actual override;
// native formatters, including C++ subclasses, need no script engine.
static std::optional<QString> overrideText(DatePickerFormatter *formatter, const char *name,
                                            const QVariant &date, const QLocale &locale, bool verbose, int arity)
{
    const auto *meta = formatter->metaObject();
    for (int i = meta->methodCount() - 1; i >= DatePickerFormatter::staticMetaObject.methodCount(); --i) {
        if (meta->method(i).name() != name) continue;
        auto *context = qmlContext(formatter);
        if (!context || !context->isValid()) break;
        auto *engine = context->engine();
        const auto receiver = engine->toScriptValue(formatter);
        const auto callback = receiver.property(QString::fromLatin1(name));
        if (!callback.isCallable()) break;
        QJSValueList args{engine->toScriptValue(date), engine->toScriptValue(locale)};
        if (arity == 3) args.append(verbose);
        const auto result = callback.callWithInstance(receiver, args);
        if (result.isError()) {
            engine->throwError(result);
            return QString();
        }
        return result.toString();
    }
    return std::nullopt;
}

QString formatDate(DatePickerFormatter *formatter, const QVariant &date, const QLocale &locale, bool verbose)
{
    if (const auto text = overrideText(formatter, "formatDate", date, locale, verbose, 3)) return *text;
    return formatter->formatDate(date, locale, verbose);
}

QString formatMonth(DatePickerFormatter *formatter, const QVariant &date, const QLocale &locale)
{
    if (const auto text = overrideText(formatter, "formatMonthYear", date, locale, false, 2)) return *text;
    return formatter->formatMonthYear(date, locale);
}

} // namespace calendar

DateText::DateText(QQuickItem *parent) : QQuickPaintedItem(parent)
{
    connect(this, &DateText::textChanged, this, &DateText::measure);
    connect(this, &DateText::fontChanged, this, &DateText::measure);
}

void DateText::setText(const QString &v)
{
    if (m_text.assign(v))
        emit textChanged();
}

void DateText::defaultText(const QString &v)
{
    if (m_text.followsTheme() && m_text.update(v))
        emit textChanged();
}

void DateText::setColor(const QColor &v)
{
    if (m_color.assign(v)) {
        update();
        emit colorChanged();
    }
}

void DateText::setFont(const QFont &v)
{
    if (m_font.assign(v))
        emit fontChanged();
}

void DateText::defaultStyle(TypeStyle *style)
{
    if (m_font.followsTheme() && m_font.update(style->font()))
        emit fontChanged();
    if (m_color.followsTheme() && m_color.update(message::palette()->onSurfaceVariant())) {
        update();
        emit colorChanged();
    }
}

void DateText::setElide(int mode)
{
    if (m_elide == mode) return;
    m_elide = mode;
    update();
    emit elideChanged();
}

void DateText::setHorizontalAlignment(int value)
{
    if (m_hAlign == value) return;
    m_hAlign = value;
    update();
    emit alignmentChanged();
}

void DateText::setVerticalAlignment(int value)
{
    if (m_vAlign == value) return;
    m_vAlign = value;
    update();
    emit alignmentChanged();
}

void DateText::measure()
{
    const QFontMetricsF metrics(font());
    setImplicitSize(qCeil(metrics.horizontalAdvance(text())), qCeil(metrics.height()));
    setBaselineOffset(metrics.ascent());
    update();
}

void DateText::paint(QPainter *painter)
{
    painter->setFont(font());
    painter->setPen(color());
    const QString line = m_elide == Qt::ElideNone ? text()
        : QFontMetricsF(font()).elidedText(text(), Qt::TextElideMode(m_elide), width());
    painter->drawText(boundingRect(), m_hAlign | m_vAlign | Qt::TextSingleLine | Qt::AlignAbsolute, line);
}

DateHeaderText::DateHeaderText(TypeStyle *style, QQuickItem *parent) : DateText(parent)
{
    defaultStyle(style);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, [this, style] { defaultStyle(style); });
    connect(this, &DateText::textChanged, this, [this] { expose(this); });
}

void DateHeaderText::setDisplayMode(int value)
{
    if (m_mode == value) return;
    m_mode = value;
    refreshText();
    emit displayModeChanged();
}

void DateHeaderText::componentComplete()
{
    DateText::componentComplete();
    expose(this);
}

void DateHeaderText::expose(QObject *owner)
{
    auto *context = qmlContext(owner);
    if (!context || !context->isValid()) return;
    message::attached(this, "Accessible.role", int(QAccessible::StaticText), owner);
    message::attached(this, "Accessible.name", description(), owner);
}

bool DateHeaderText::event(QEvent *event)
{
    if (event->type() == QEvent::LanguageChange)
        refreshText();
    return DateText::event(event);
}

DateHeadline::DateHeadline(TypeStyle *style, QQuickItem *parent) : DateHeaderText(style, parent)
{
    setElide(Qt::ElideRight);
    m_formatter.set(this, new DatePickerFormatter(this));
}

void DateHeadline::setDateFormatter(DatePickerFormatter *value)
{
    if (m_formatter == value) return;
    if (m_formatter)
        disconnect(m_formatter, nullptr, this, nullptr);
    m_formatter.set(this, value);
    if (value) {
        message::observe(value, this, "refreshText()");
        connect(value, &QObject::destroyed, this, [this] {
            refreshText();
            emit dateFormatterChanged();
        });
    }
    refreshText();
    emit dateFormatterChanged();
}

void DateHeadline::setLocale(const QVariant &value)
{
    if (value.value<QObject *>() || m_locale == value) return;
    m_locale = value;
    refreshText();
    emit localeChanged();
}

QString DateHeadline::formatted(const QVariant &millis, const QString &empty, bool verbose) const
{
    if (millis.isNull() || !m_formatter)
        return empty;
    return calendar::formatDate(m_formatter, millis, m_locale.value<QLocale>(), verbose);
}

void DateHeadline::refreshText()
{
    defaultText(compose(false));
}

} // namespace md3e
