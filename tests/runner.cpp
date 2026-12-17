// qmltestrunner loads the QML modules from the build tree; this executable
// exists so that the module plugins are linked and their resources registered
// in the same build. It is not run directly.
#include <QGuiApplication>
int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    return 0;
}
