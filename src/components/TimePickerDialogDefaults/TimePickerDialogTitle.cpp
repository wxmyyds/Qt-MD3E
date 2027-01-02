#include "TimePickerDialogTitle.h"
#include "../TooltipBox/MessageItems.h"

#include <QCoreApplication>
#include <QPainter>
#include <QQmlEngine>

namespace md3e {

TimePickerDialogTitle::TimePickerDialogTitle(QQuickItem *parent) : QQuickPaintedItem(parent)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &TimePickerDialogTitle::refresh);
    connect(Typography::instance()->labelMedium(), &TypeStyle::familyChanged, this, &TimePickerDialogTitle::refresh);
    refresh();
    updateText();
}

void TimePickerDialogTitle::componentComplete()
{
    QQuickPaintedItem::componentComplete();
    if (auto *engine = qmlEngine(this))
        connect(engine, &QJSEngine::uiLanguageChanged, this, &TimePickerDialogTitle::updateText);
    message::attached(this, "Accessible.role", int(QAccessible::StaticText));
    message::attached(this, "Accessible.name", text());
}

bool TimePickerDialogTitle::event(QEvent *event)
{
    if (event->type() == QEvent::LanguageChange)
        updateText();
    return QQuickPaintedItem::event(event);
}

void TimePickerDialogTitle::setDisplayMode(int mode)
{
    if (m_displayMode == mode)
        return;
    m_displayMode = mode;
    updateText();
    emit displayModeChanged();
}

void TimePickerDialogTitle::setText(const QString &value)
{
    if (m_text.assign(value)) {
        measure();
        emit textChanged();
    }
}

void TimePickerDialogTitle::setColor(const QColor &value)
{
    if (m_color.assign(value)) {
        update();
        emit colorChanged();
    }
}

void TimePickerDialogTitle::setFont(const QFont &value)
{
    if (m_font.assign(value)) {
        measure();
        emit fontChanged();
    }
}

void TimePickerDialogTitle::refresh()
{
    if (m_color.followsTheme() && m_color.update(message::palette()->onSurfaceVariant())) {
        update();
        emit colorChanged();
    }
    if (m_font.followsTheme()) {
        const auto *style = Typography::instance()->labelMedium();
        QFont font;
        if (!style->family().isEmpty())
            font.setFamily(style->family());
        font.setPixelSize(style->pixelSize());
        font.setWeight(QFont::Weight(style->weight()));
        if (m_font.update(font)) {
            measure();
            emit fontChanged();
        }
    }
}

void TimePickerDialogTitle::updateText()
{
    if (!m_text.followsTheme())
        return;
    const auto label = m_displayMode == TimePickerDisplayMode::Input
        ? QCoreApplication::translate("TimePickerDialogDefaults", "Enter time")
        : QCoreApplication::translate("TimePickerDialogDefaults", "Select time");
    if (m_text.update(label)) {
        measure();
        emit textChanged();
    }
}

void TimePickerDialogTitle::measure()
{
    const QFontMetricsF metrics(font());
    setImplicitSize(qCeil(metrics.horizontalAdvance(text())), qCeil(metrics.height()));
    setBaselineOffset(metrics.ascent());
    message::attached(this, "Accessible.name", text());
    update();
}

void TimePickerDialogTitle::paint(QPainter *painter)
{
    painter->setFont(font());
    painter->setPen(color());
    painter->drawText(QPointF(0, baselineOffset()), text());
}

} // namespace md3e
