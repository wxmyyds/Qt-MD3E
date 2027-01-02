#include "WavyProgressIndicatorDefaults.h"

#include <QQmlEngine>

#include "Appearance.h"

namespace md3e {

// The QML property is a first-class function. Wrap a native method only when
// that property is read; the renderer calls amplitudeForProgress directly.
class ProgressAmplitude final : public QObject {
    Q_OBJECT

  public:
    explicit ProgressAmplitude(QJSEngine *engine) : QObject(engine)
    {
        // Keep the original receiver even for item.amplitude(p) calls.
        const QJSValue receiver = engine->newQObject(this);
        const QJSValue method = receiver.property(QStringLiteral("value"));
        callback = method.property(QStringLiteral("bind")).callWithInstance(method, {receiver});
    }

    QJSValue callback;
    Q_INVOKABLE qreal value(qreal progress) const
    {
        return WavyProgressIndicatorDefaults::amplitudeForProgress(progress);
    }
};

QJSValue WavyProgressIndicatorDefaults::amplitudeCallback(const QObject *receiver)
{
    auto *engine = qjsEngine(receiver);
    if (!engine)
        return {};
    auto *adapter = engine->findChild<ProgressAmplitude *>(Qt::FindDirectChildrenOnly);
    if (!adapter)
        adapter = new ProgressAmplitude(engine);
    return adapter->callback;
}

WavyProgressIndicatorDefaults::WavyProgressIndicatorDefaults(QObject *parent) : QObject(parent)
{
    refresh();
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &WavyProgressIndicatorDefaults::refresh);
}

void WavyProgressIndicatorDefaults::refresh()
{
    const auto assign = [this](auto &current, const auto &value, auto changed) {
        if (current != value) {
            current = value;
            emit (this->*changed)();
        }
    };
    assign(m_color, Appearance::token("progressIndicator.indicatorColor").value<QColor>(),
           &WavyProgressIndicatorDefaults::indicatorColorChanged);
    assign(m_trackColor, Appearance::token("progressIndicator.trackColor").value<QColor>(),
           &WavyProgressIndicatorDefaults::trackColorChanged);
    assign(m_linearWavelength, Appearance::token("progressIndicator.linearWavelength").toReal(),
           &WavyProgressIndicatorDefaults::linearDeterminateWavelengthChanged);
    assign(m_linearIndeterminateWavelength, Appearance::token("progressIndicator.linearIndeterminateWavelength").toReal(),
           &WavyProgressIndicatorDefaults::linearIndeterminateWavelengthChanged);
    assign(m_circularWavelength, Appearance::token("progressIndicator.circularWavelength").toReal(),
           &WavyProgressIndicatorDefaults::circularWavelengthChanged);
    assign(m_width, Appearance::token("progressIndicator.linearDefaultWidth").toReal(),
           &WavyProgressIndicatorDefaults::linearContainerWidthChanged);
    assign(m_stopSize, Appearance::token("progressIndicator.stopSize").toReal(),
           &WavyProgressIndicatorDefaults::linearTrackStopIndicatorSizeChanged);
    const qreal gap = Appearance::token("progressIndicator.gapSize").toReal();
    if (m_gapSize != gap) {
        m_gapSize = gap;
        emit linearIndicatorTrackGapSizeChanged();
        emit circularIndicatorTrackGapSizeChanged();
    }
}

} // namespace md3e

#include "WavyProgressIndicatorDefaults.moc"
