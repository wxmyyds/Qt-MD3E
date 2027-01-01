#include "StateLayer.h"
#include "ThemeController.h"

#include <QQuickWindow>
#include <QtTest>

class StateLayerTest : public QObject {
    Q_OBJECT

  private slots:
    void nativeWindow()
    {
        // The native path must work with QGuiApplication alone, without a QML engine.
        QQuickWindow window;
        window.resize(160, 96);
        window.setColor(Qt::white);
        md3e::StateLayer layer(window.contentItem());
        layer.setPosition({16, 16});
        layer.setSize({128, 64});
        layer.setLayerRadius(100);
        layer.setBottomLeftRadius(0);
        layer.setDraggedOpacity(1);
        layer.setDragged(true);
        window.show();
        QVERIFY(QTest::qWaitForWindowExposed(&window));

        const auto pixel = [&](int x, int y) {
            const auto p = layer.mapToScene(QPointF(x, y)) * window.effectiveDevicePixelRatio();
            return window.grabWindow().pixelColor(p.toPoint());
        };
        auto *theme = md3e::ThemeController::instance();
        QTRY_COMPARE(pixel(64, 32), theme->colors()->onSurface());
        QCOMPARE(pixel(2, 2), QColor(Qt::white));
        QCOMPARE(pixel(2, 62), layer.activeColor());
        theme->setDark(!theme->dark());
        QTRY_COMPARE(pixel(64, 32), theme->colors()->onSurface());
        layer.setColor(Qt::blue);
        theme->setDark(!theme->dark());
        QTRY_COMPARE(pixel(64, 32), QColor(Qt::blue));

        QQuickItem *ink = layer.childItems().constFirst();
        QSignalSpy states(&layer, &md3e::StateLayer::activeStateChanged);
        layer.setPressed(true);
        QCOMPARE(states.count(), 0);
        layer.setDragged(false);
        QCOMPARE(states.count(), 1);
        QCOMPARE(layer.activeState(), QStringLiteral("pressed"));
        QTRY_VERIFY(ink->opacity() == layer.pressedOpacity());
        window.contentItem()->setEnabled(false);
        QCOMPARE(ink->opacity(), 0.0);
        QTRY_COMPARE(pixel(64, 32), QColor(Qt::white));
        window.contentItem()->setEnabled(true);
        QTRY_VERIFY(ink->opacity() == layer.pressedOpacity());
        QTRY_VERIFY(pixel(64, 32) != QColor(Qt::white));
    }
};

QTEST_MAIN(StateLayerTest)
#include "test_state_layer.moc"
