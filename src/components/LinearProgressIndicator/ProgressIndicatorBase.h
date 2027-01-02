#pragma once

#include "ProgressMath.h"
#include "../ProgressIndicatorDefaults/ProgressIndicatorDefaults.h"

#include <QJSValue>
#include <QQuickPaintedItem>

#include <optional>

QT_BEGIN_NAMESPACE
class QAbstractAnimation;
QT_END_NAMESPACE

namespace md3e {

class ProgressIndicatorBase : public QQuickPaintedItem {
    Q_OBJECT
    Q_PROPERTY(qreal progress READ progress WRITE setProgress NOTIFY progressChanged FINAL)
    Q_PROPERTY(QColor color READ color WRITE setColor NOTIFY colorChanged FINAL)
    Q_PROPERTY(QColor trackColor READ trackColor WRITE setTrackColor NOTIFY trackColorChanged FINAL)
    Q_PROPERTY(qreal strokeWidth READ strokeWidth WRITE setStrokeWidth NOTIFY strokeWidthChanged FINAL)
    Q_PROPERTY(qreal trackStrokeWidth READ trackStrokeWidth WRITE setTrackStrokeWidth NOTIFY trackStrokeWidthChanged FINAL)
    Q_PROPERTY(int strokeCap READ strokeCap WRITE setStrokeCap NOTIFY strokeCapChanged FINAL)
    Q_PROPERTY(qreal gapSize READ gapSize WRITE setGapSize NOTIFY gapSizeChanged FINAL)
    Q_PROPERTY(qreal stopSize READ stopSize WRITE setStopSize NOTIFY stopSizeChanged FINAL)
    Q_PROPERTY(bool drawStopIndicator READ drawStopIndicator WRITE setDrawStopIndicator NOTIFY drawStopIndicatorChanged FINAL)
    Q_PROPERTY(QJSValue amplitude READ amplitude WRITE setAmplitude NOTIFY amplitudeChanged FINAL)
    Q_PROPERTY(qreal wavelength READ wavelength WRITE setWavelength NOTIFY wavelengthChanged FINAL)
    Q_PROPERTY(qreal waveSpeed READ waveSpeed WRITE setWaveSpeed NOTIFY waveSpeedChanged FINAL)

    Q_PROPERTY(bool determinate READ determinate NOTIFY determinateChanged FINAL)
    Q_PROPERTY(qreal clampedProgress READ clampedProgress NOTIFY clampedProgressChanged FINAL)
    Q_PROPERTY(bool valid READ valid NOTIFY validChanged FINAL)
    Q_PROPERTY(qreal maxStroke READ maxStroke NOTIFY maxStrokeChanged FINAL)
    Q_PROPERTY(qreal value READ clampedProgress NOTIFY valueChanged FINAL)
    Q_PROPERTY(qreal minimumValue READ minimumValue CONSTANT FINAL)
    Q_PROPERTY(qreal maximumValue READ maximumValue CONSTANT FINAL)
    Q_PROPERTY(QObject *spec READ spec CONSTANT FINAL)
    Q_PROPERTY(QObject *math READ math CONSTANT FINAL)

    Q_PROPERTY(bool _isCircular READ isCircular CONSTANT FINAL)
    Q_PROPERTY(bool _wavy READ isWavy CONSTANT FINAL)
    Q_PROPERTY(bool _buttCap READ buttCap NOTIFY strokeCapChanged FINAL)
    Q_PROPERTY(qreal _peakWavePx READ peakWavePx NOTIFY peakWavePxChanged FINAL)
    Q_PROPERTY(qreal _circularNominalSize READ circularNominalSize NOTIFY circularNominalSizeChanged FINAL)
    Q_PROPERTY(bool _playingIndeterminate READ playingIndeterminate NOTIFY animationChanged FINAL)
    Q_PROPERTY(qreal _displayedProgress READ displayedProgress NOTIFY animationChanged FINAL)
    Q_PROPERTY(bool _animating READ animating NOTIFY animatingChanged FINAL)
    Q_PROPERTY(qreal _cycleMs READ cycleMs NOTIFY animationChanged FINAL)
    Q_PROPERTY(qreal _wavePhase READ wavePhase NOTIFY animationChanged FINAL)
    Q_PROPERTY(qreal _ampCurrent READ currentAmplitude NOTIFY animationChanged FINAL)
    Q_PROPERTY(qreal _targetAmpFactor READ targetAmplitude NOTIFY animationChanged FINAL)
    Q_PROPERTY(int _handoffStage READ handoffStage NOTIFY animationChanged FINAL)
    Q_PROPERTY(qreal _handoffFraction READ handoffFraction NOTIFY animationChanged FINAL)
    Q_PROPERTY(bool _drawSecondLine READ drawSecondLine NOTIFY animationChanged FINAL)

  public:
    ~ProgressIndicatorBase() override;
    qreal progress() const { return m_progress; }
    void setProgress(qreal value);
    QColor color() const { return m_style.color; }
    void setColor(const QColor &value) { setOverride(m_overrides.color, value); }
    QColor trackColor() const { return m_style.trackColor; }
    void setTrackColor(const QColor &value) { setOverride(m_overrides.trackColor, value); }
    qreal strokeWidth() const { return m_style.strokeWidth; }
    void setStrokeWidth(qreal value) { setOverride(m_overrides.strokeWidth, value); }
    qreal trackStrokeWidth() const { return m_style.trackStrokeWidth; }
    void setTrackStrokeWidth(qreal value) { setOverride(m_overrides.trackStrokeWidth, value); }
    int strokeCap() const { return m_strokeCap; }
    void setStrokeCap(int value);
    qreal gapSize() const { return m_style.gapSize; }
    void setGapSize(qreal value) { setOverride(m_overrides.gapSize, value); }
    qreal stopSize() const { return m_style.stopSize; }
    void setStopSize(qreal value) { setOverride(m_overrides.stopSize, value); }
    bool drawStopIndicator() const { return m_drawStopIndicator; }
    void setDrawStopIndicator(bool value);
    QJSValue amplitude() const;
    void setAmplitude(const QJSValue &value);
    qreal wavelength() const { return m_style.wavelength; }
    void setWavelength(qreal value) { setOverride(m_overrides.wavelength, value); }
    qreal waveSpeed() const { return m_style.waveSpeed; }
    void setWaveSpeed(qreal value) { setOverride(m_overrides.waveSpeed, value); }

    bool determinate() const { return qIsFinite(m_progress); }
    qreal clampedProgress() const { return determinate() ? qBound<qreal>(0, m_progress, 1) : 0; }
    bool valid() const { return m_style.valid; }
    qreal maxStroke() const { return qMax(strokeWidth(), trackStrokeWidth()); }
    qreal minimumValue() const { return 0; }
    qreal maximumValue() const { return 1; }
    QObject *spec() const { return m_spec; }
    QObject *math() { return &m_math; }

    Q_INVOKABLE void advance(qreal ms);
    void paint(QPainter *painter) override;

  signals:
    void progressChanged();
    void colorChanged();
    void trackColorChanged();
    void strokeWidthChanged();
    void trackStrokeWidthChanged();
    void strokeCapChanged();
    void gapSizeChanged();
    void stopSizeChanged();
    void drawStopIndicatorChanged();
    void amplitudeChanged();
    void wavelengthChanged();
    void waveSpeedChanged();
    void determinateChanged();
    void clampedProgressChanged();
    void validChanged();
    void maxStrokeChanged();
    void valueChanged();
    void peakWavePxChanged();
    void circularNominalSizeChanged();
    void animationChanged();
    void animatingChanged();

  protected:
    enum class Shape { Linear, Circular };
    enum class Wave { Flat, Wavy };
    ProgressIndicatorBase(Shape shape, Wave wave, QQuickItem *parent);
    void componentComplete() override;
    void geometryChange(const QRectF &newGeometry, const QRectF &oldGeometry) override;

  private slots:
    void updateMirroring();

  private:
    enum Handoff { Idle, ExitBars, EnterDeterminate };
    struct Overrides {
        std::optional<QColor> color, trackColor;
        std::optional<qreal> strokeWidth, trackStrokeWidth, gapSize, stopSize, wavelength, waveSpeed;
    };
    struct Style {
        QColor color, trackColor;
        qreal strokeWidth = 0, trackStrokeWidth = 0, gapSize = 0, stopSize = 0;
        qreal wavelength = 0, waveSpeed = 0, peakWavePx = 0, circularNominalSize = 0;
        qreal cycleDuration = 0, amplitudeDuration = 0, progressDuration = 0;
        bool valid = true;
    };

    template<typename T> void setOverride(std::optional<T> &field, const T &value)
    {
        if (field == value)
            return;
        field = value;
        resolveStyle();
    }

    bool isCircular() const { return m_shape == Shape::Circular; }
    bool isWavy() const { return m_wave == Wave::Wavy; }
    bool buttCap() const { return m_strokeCap == ProgressIndicatorDefaults::Butt; }
    qreal peakWavePx() const { return m_style.peakWavePx; }
    qreal circularNominalSize() const { return m_style.circularNominalSize; }
    bool animating() const { return m_animating; }
    bool playingIndeterminate() const { return !determinate() || m_stage == ExitBars; }
    qreal displayedProgress() const { return clampedProgress() * (m_stage == EnterDeterminate ? m_fraction : 1); }
    qreal cycleMs() const { return m_cycleMs; }
    qreal wavePhase() const { return m_wavePhase; }
    qreal currentAmplitude() const { return m_ampCurrent; }
    qreal targetAmplitude() const { return m_ampTarget; }
    int handoffStage() const { return m_stage; }
    qreal handoffFraction() const { return m_fraction; }
    bool drawSecondLine() const { return m_drawSecondLine; }

    void resolveStyle();
    void updateAnimation();
    qreal evaluateAmplitude() const;
    void syncAmplitude(bool immediate);
    void startHandoff();
    void enterLinear();
    void paintLinear(QPainter &painter) const;
    void paintCircular(QPainter &painter) const;

    const Shape m_shape;
    const Wave m_wave;
    QObject *const m_spec;
    ProgressMath m_math{this};
    Overrides m_overrides;
    Style m_style;
    qreal m_progress = qQNaN();
    int m_strokeCap = ProgressIndicatorDefaults::Round;
    bool m_drawStopIndicator = true;
    bool m_mirrored = false;
    bool m_hiddenForInvalid = false;
    std::optional<QJSValue> m_amplitude;

    QAbstractAnimation *m_clock = nullptr;
    QMetaObject::Connection m_windowVisibility;
    bool m_ready = false;
    bool m_animating = false;
    qreal m_cycleMs = 0;
    qreal m_wavePhase = 0;
    qreal m_ampCurrent = 0, m_ampFrom = 0, m_ampTarget = 0, m_ampElapsed = 0;
    Handoff m_stage = Idle;
    bool m_drawSecondLine = true;
    qreal m_fraction = 1;
    qreal m_handoffElapsed = 0, m_handoffDuration = 0;
    ProgressMath::Arc m_startArc{};
};

} // namespace md3e
