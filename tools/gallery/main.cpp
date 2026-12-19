#include <QDir>
#include <QGuiApplication>
#include <QQmlApplicationEngine>

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("Qt-MD3E-Gallery"));
    app.setOrganizationName(QStringLiteral("Qt-MD3E"));

    QQmlApplicationEngine engine;

    const QStringList qmlRoots = {
        qEnvironmentVariable("MD3E_QML_DIR"),
        QDir(QCoreApplication::applicationDirPath()).filePath(QStringLiteral("../qml")),
        QDir(QCoreApplication::applicationDirPath()).filePath(QStringLiteral("qml")),
    };
    for (const QString &root : qmlRoots) {
        if (!root.isEmpty() && QDir(root).exists()) {
            engine.addImportPath(QDir(root).absolutePath());
            break;
        }
    }

    engine.loadFromModule(QStringLiteral("QtMD3E.Gallery"), QStringLiteral("Main"));
    if (engine.rootObjects().isEmpty())
        return 1;
    return app.exec();
}
