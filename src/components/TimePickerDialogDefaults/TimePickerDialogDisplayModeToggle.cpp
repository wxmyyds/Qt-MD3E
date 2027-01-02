#include "TimePickerDialogDisplayModeToggle.h"
#include "../Button/ButtonStyle.h"
#include "../TooltipBox/MessageItems.h"
#include "MaterialSymbol.h"

#include <QCoreApplication>
#include <QQmlEngine>

namespace md3e {

TimePickerDialogToggle::TimePickerDialogToggle(int pickerMode, QQuickItem *parent)
    : ButtonInput(parent), m_pickerMode(pickerMode), m_mode(pickerMode),
      m_content(new IconButtonContent(this, nullptr, IconButtonContent::Variant::Standard)),
      m_symbol(new MaterialSymbol)
{
    connect(m_content, &IconButtonContent::shapeChanged, this, &TimePickerDialogToggle::shapeChanged);
    connect(m_content, &IconButtonContent::shapesChanged, this, &TimePickerDialogToggle::shapesChanged);
    connect(m_content, &IconButtonContent::colorsChanged, this, &TimePickerDialogToggle::colorsChanged);
    connect(m_content, &IconButtonContent::borderChanged, this, &TimePickerDialogToggle::borderChanged);
    connect(m_content, &IconButtonContent::containerSizeChanged, this, &TimePickerDialogToggle::containerSizeChanged);
    connect(m_content, &IconButtonContent::minimumChanged, this, [this](const QSizeF &minimum) {
        setImplicitSize(minimum.width(), minimum.height());
        setLayoutMinimum(minimum);
    });
    connect(this, &ButtonInput::clicked, this, [this] {
        button::invoke(this, m_onClick.isUndefined() ? m_callback : m_onClick);
    });
    m_content->initialize();
    // The toggle may also be used outside a dialog. Keep the standalone
    // colors live when there is no content-color host in the parent chain.
    auto *factoryColors = colors();
    auto *liveColors = new IconButtonColors(this);
    liveColors->set_followHostContentColor(true);
    setColors(liveColors);
    delete factoryColors;
    // Add only after construction: ButtonRow inspects each child's icon
    // properties immediately when its visual parent changes.
    m_symbol->setParent(m_content);
    m_symbol->setParentItem(m_content);
    updateMode();
}

void TimePickerDialogToggle::componentComplete()
{
    ButtonInput::componentComplete();
    message::attached(m_symbol, "Accessible.ignored", true, this);
    if (auto *engine = qmlEngine(this))
        connect(engine, &QJSEngine::uiLanguageChanged, this, &TimePickerDialogToggle::updateMode);
}

bool TimePickerDialogToggle::event(QEvent *event)
{
    if (event->type() == QEvent::LanguageChange)
        updateMode();
    return ButtonInput::event(event);
}

void TimePickerDialogToggle::setDisplayMode(int mode)
{
    if (m_mode == mode)
        return;
    m_mode = mode;
    updateMode();
    emit displayModeChanged();
}

void TimePickerDialogToggle::setOnDisplayModeChange(const QJSValue &callback)
{
    if (m_callback.strictlyEquals(callback))
        return;
    m_callback = callback;
    emit onDisplayModeChangeChanged();
}

void TimePickerDialogToggle::setOnClick(const QJSValue &callback)
{
    if (m_onClick.strictlyEquals(callback))
        return;
    m_onClick = callback;
    emit onClickChanged();
}

void TimePickerDialogToggle::updateMode()
{
    if (m_mode == m_pickerMode) {
        m_symbol->setText(QStringLiteral("keyboard"));
        setAccessibleName(QCoreApplication::translate("TimePickerDialogDefaults", "Switch to text input"));
    } else if (m_pickerMode == TimePickerDisplayMode::Scroll) {
        m_symbol->setText(QStringLiteral("swipe_vertical"));
        setAccessibleName(QCoreApplication::translate("TimePickerDialogDefaults", "Switch to scroll"));
    } else {
        m_symbol->setText(QStringLiteral("schedule"));
        setAccessibleName(QCoreApplication::translate("TimePickerDialogDefaults", "Switch to clock"));
    }
}

} // namespace md3e
