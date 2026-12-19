#include <QDebug>
#include <QDir>
#include <QDirIterator>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QTimer>
#include <QWindow>

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("Qt-MD3E-Gallery"));
    app.setOrganizationName(QStringLiteral("Qt-MD3E"));

    QQmlApplicationEngine engine;

    QString qmlRoot;
    const QStringList qmlRoots = {
        qEnvironmentVariable("MD3E_QML_DIR"),
        QDir(QCoreApplication::applicationDirPath()).filePath(QStringLiteral("../qml")),
        QDir(QCoreApplication::applicationDirPath()).filePath(QStringLiteral("qml")),
    };
    for (const QString &root : qmlRoots) {
        if (!root.isEmpty() && QDir(root).exists()) {
            qmlRoot = QDir(root).absolutePath();
            engine.addImportPath(qmlRoot);
            break;
        }
    }

    QFileSystemWatcher watcher;
    const auto watchQmlTree = [&watcher](const QString &root) {
        if (root.isEmpty() || !QDir(root).exists())
            return;
        QDirIterator it(root, {QStringLiteral("*.qml"), QStringLiteral("qmldir")}, QDir::Files,
                        QDirIterator::Subdirectories);
        while (it.hasNext()) {
            const QString path = it.next();
            const QFileInfo info(path);
            watcher.addPath(info.absoluteFilePath());
            watcher.addPath(info.absolutePath());
            const QString canonical = info.canonicalFilePath();
            if (!canonical.isEmpty()) {
                watcher.addPath(canonical);
                watcher.addPath(QFileInfo(canonical).absolutePath());
            }
        }
    };
    watchQmlTree(qmlRoot);

    QTimer reloadTimer;
    reloadTimer.setSingleShot(true);
    reloadTimer.setInterval(180);

    const auto reload = [&]() {
        QList<QObject *> oldRoots = engine.rootObjects();
        for (QObject *object : oldRoots) {
            if (auto *window = qobject_cast<QWindow *>(object))
                window->hide();
        }
        watchQmlTree(qmlRoot);
        engine.clearComponentCache();
        engine.loadFromModule(QStringLiteral("QtMD3E.Gallery"), QStringLiteral("Main"));
        const QList<QObject *> roots = engine.rootObjects();
        if (roots.size() > oldRoots.size()) {
            for (QObject *object : oldRoots)
                object->deleteLater();
        } else {
            qWarning() << "Qt-MD3E-Gallery: reload failed; keeping the previous view.";
            for (QObject *object : oldRoots) {
                if (auto *window = qobject_cast<QWindow *>(object))
                    window->show();
            }
        }
    };

    const auto scheduleReload = [&reloadTimer]() { reloadTimer.start(); };
    QObject::connect(&watcher, &QFileSystemWatcher::fileChanged, &reloadTimer, scheduleReload);
    QObject::connect(&watcher, &QFileSystemWatcher::directoryChanged, &reloadTimer, scheduleReload);
    QObject::connect(&reloadTimer, &QTimer::timeout, &engine, reload);

    engine.loadFromModule(QStringLiteral("QtMD3E.Gallery"), QStringLiteral("Main"));
    if (engine.rootObjects().isEmpty())
        return 1;
    return app.exec();
}
