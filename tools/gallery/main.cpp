#include <QDebug>
#include <QDir>
#include <QGuiApplication>
#include <QQmlApplicationEngine>

#ifdef MD3E_HAS_MCU
#include "McuColorEngine.h"
#include <QFile>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QStandardPaths>
#include <QUrl>

// Only the development preview reads desktop settings. The library never does.
static QString wallpaperSeed()
{
    const auto configHome = qEnvironmentVariable("CLAVIS_CONFIG_HOME",
        QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/clavis"));
    QFile config(qEnvironmentVariable("CLAVIS_PERSONALIZATION_CONFIG", configHome + QStringLiteral("/config.json")));
    if (!config.exists())
        return {};
    if (!config.open(QIODevice::ReadOnly)) {
        qWarning() << "Gallery: cannot read wallpaper configuration:" << config.errorString();
        return {};
    }
    const auto settings = QJsonDocument::fromJson(config.readAll());
    if (!settings.isObject()) {
        qWarning() << "Gallery: invalid wallpaper configuration";
        return {};
    }
    const auto wallpaper = settings.object().value(QStringLiteral("wallpaper")).toObject();
    QString path = wallpaper.value(QStringLiteral("path")).toString();
    if (path.isEmpty())
        return {};
    if (path.startsWith(QStringLiteral("file:")))
        path = QUrl(path).toLocalFile();
    if (!QDir::isAbsolutePath(path) || !QFileInfo(path).isFile()) {
        qWarning() << "Gallery: wallpaper is not a local image file";
        return {};
    }
    const QColor seed = md3e::McuColorEngine().seedFromImage(path);
    if (!seed.isValid()) {
        qWarning() << "Gallery: cannot extract a seed from the wallpaper image";
        return {};
    }
    return seed.name();
}
#endif

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("Qt-MD3E-Gallery"));
    app.setOrganizationName(QStringLiteral("Qt-MD3E"));

    QQmlApplicationEngine engine;

    const QDir qmlRoot(qEnvironmentVariable("MD3E_QML_DIR"));
    if (qEnvironmentVariableIsEmpty("MD3E_QML_DIR")
        || !qmlRoot.exists(QStringLiteral("QtMD3E/Gallery/qmldir"))
        || !qmlRoot.exists(QStringLiteral("QtMD3E/Gallery/Main.qml"))) {
        qCritical() << "Missing Gallery QML in" << qmlRoot.absolutePath();
        return 1;
    }
    engine.addImportPath(qmlRoot.absolutePath());
#ifdef MD3E_HAS_MCU
    const QString seed = wallpaperSeed();
    if (!seed.isEmpty())
        engine.setInitialProperties({{QStringLiteral("wallpaperSeed"), seed}});
#endif
    engine.loadFromModule(QStringLiteral("QtMD3E.Gallery"), QStringLiteral("Main"));
    if (engine.rootObjects().isEmpty())
        return 1;
    return app.exec();
}
