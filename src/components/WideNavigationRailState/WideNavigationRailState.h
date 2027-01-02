#pragma once

#include <QObject>
#include <QPropertyAnimation>
#include <QQmlParserStatus>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class WideNavigationRailState : public QObject, public QQmlParserStatus {
    Q_OBJECT
    QML_ELEMENT
    Q_INTERFACES(QQmlParserStatus)

    Q_PROPERTY(int initialValue READ initialValue WRITE setInitialValue NOTIFY initialValueChanged FINAL)
    Q_PROPERTY(int currentValue READ currentValue WRITE setCurrentValue NOTIFY currentValueChanged FINAL)
    Q_PROPERTY(int targetValue READ targetValue WRITE setTargetValue NOTIFY targetValueChanged FINAL)
    Q_PROPERTY(bool isAnimating READ isAnimating NOTIFY isAnimatingChanged FINAL)
    Q_PROPERTY(qreal _progress READ progress WRITE setProgress NOTIFY _progressChanged FINAL)

  public:
    explicit WideNavigationRailState(QObject *parent = nullptr);

    int initialValue() const { return m_initialValue; }
    void setInitialValue(int value);
    int currentValue() const { return m_currentValue; }
    void setCurrentValue(int value);
    int targetValue() const { return m_targetValue; }
    void setTargetValue(int value);
    bool isAnimating() const { return m_motion.state() == QAbstractAnimation::Running; }
    qreal progress() const { return m_progress; }
    void setProgress(qreal progress);

    Q_INVOKABLE void expand();
    Q_INVOKABLE void collapse();
    Q_INVOKABLE void toggle();
    Q_INVOKABLE void snapTo(int value);

    void classBegin() override { m_usesInitial = false; }
    void componentComplete() override { snapTo(m_initialValue); }

  signals:
    void initialValueChanged();
    void currentValueChanged();
    void targetValueChanged();
    void isAnimatingChanged();
    void _progressChanged();

  private:
    void animateTo(int value);
    void applyValue(int value);

    int m_initialValue;
    int m_currentValue;
    int m_targetValue;
    qreal m_progress = 0;
    bool m_usesInitial = true;
    QPropertyAnimation m_motion;
};

} // namespace md3e
