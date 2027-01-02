#include "Fonts.h"
#include "ThemeController.h"

#include <QEvent>
#include <QFontDatabase>
#include <QGuiApplication>
#include <QJSEngine>

namespace md3e {

Fonts::Fonts() : m_defaultUi(QGuiApplication::font().family())
{
    qGuiApp->installEventFilter(this);
}

Fonts *Fonts::instance()
{
    static Fonts fonts;
    return &fonts;
}

Fonts *Fonts::create(QQmlEngine *, QJSEngine *)
{
    QJSEngine::setObjectOwnership(instance(), QJSEngine::CppOwnership);
    return instance();
}

bool Fonts::eventFilter(QObject *watched, QEvent *event)
{
    if (event->type() == QEvent::ApplicationFontChange && watched == qGuiApp) {
        const auto family = QGuiApplication::font().family();
        if (m_defaultUi != family) {
            m_defaultUi = family;
            emit defaultUiChanged();
            if (!m_ui)
                emit uiChanged();
        }
    }
    return false;
}

QString Fonts::defaultMono() const
{
    static const QString family = ThemeController::instance()->systemFixedFontFamily();
    return family;
}

void Fonts::setUi(const QString &family)
{
    const auto previous = ui();
    m_ui = family;
    if (previous != family)
        emit uiChanged();
}

void Fonts::setMono(const QString &family)
{
    const auto previous = mono();
    m_mono = family;
    if (previous != family)
        emit monoChanged();
}

void Fonts::resetUi()
{
    const auto previous = ui();
    m_ui.reset();
    if (previous != ui())
        emit uiChanged();
}

void Fonts::resetMono()
{
    const auto previous = mono();
    m_mono.reset();
    if (previous != mono())
        emit monoChanged();
}

bool Fonts::familyAvailable(const QString &family) const
{
    const auto name = family.trimmed();
    return !name.isEmpty() && QFontDatabase::hasFamily(name);
}

} // namespace md3e
