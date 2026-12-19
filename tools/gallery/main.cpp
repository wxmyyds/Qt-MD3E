#include <QDebug>
#include <QDir>
#include <QGuiApplication>
#include <QQmlApplicationEngine>

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("Qt-MD3E-Gallery"));
    app.setOrganizationName(QStringLiteral("Qt-MD3E"));

    QQmlApplicationEngine engine;

    const QDir qmlRoot(qEnvironmentVariable("MD3E_QML_DIR",
        QDir(QCoreApplication::applicationDirPath()).filePath(QStringLiteral("../qml"))));
    if (!qmlRoot.exists(QStringLiteral("QtMD3E/Gallery/qmldir"))
        || !qmlRoot.exists(QStringLiteral("QtMD3E/Gallery/Main.qml"))) {
        qCritical() << "Missing Gallery QML in" << qmlRoot.absolutePath();
        return 1;
    }
    engine.addImportPath(qmlRoot.absolutePath());
    engine.loadFromModule(QStringLiteral("QtMD3E.Gallery"), QStringLiteral("Main"));
    if (engine.rootObjects().isEmpty())
        return 1;
    return app.exec();
}
