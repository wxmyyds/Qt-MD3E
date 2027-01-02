#pragma once

#include <QPointer>
#include <QPropertyAnimation>
#include <QQmlParserStatus>
#include <QQuickItem>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class SearchBarState : public QObject, public QQmlParserStatus {
    Q_OBJECT
    QML_ELEMENT
    Q_INTERFACES(QQmlParserStatus)

    Q_PROPERTY(int initialValue READ initialValue WRITE setInitialValue NOTIFY initialValueChanged FINAL)
    Q_PROPERTY(QObject *animationSpecForExpand READ animationSpecForExpand WRITE setAnimationSpecForExpand NOTIFY animationSpecForExpandChanged FINAL)
    Q_PROPERTY(QObject *animationSpecForCollapse READ animationSpecForCollapse WRITE setAnimationSpecForCollapse NOTIFY animationSpecForCollapseChanged FINAL)
    Q_PROPERTY(qreal progress READ progress NOTIFY progressChanged FINAL)
    Q_PROPERTY(bool isAnimating READ isAnimating NOTIFY isAnimatingChanged FINAL)
    Q_PROPERTY(int currentValue READ currentValue NOTIFY currentValueChanged FINAL)
    Q_PROPERTY(int targetValue READ targetValue NOTIFY targetValueChanged FINAL)

    Q_PROPERTY(QQuickItem *_bar READ bar WRITE setBar NOTIFY _barChanged FINAL)
    Q_PROPERTY(qreal _position READ position WRITE setPosition NOTIFY _positionChanged FINAL)
    Q_PROPERTY(qreal _target READ target WRITE setTarget NOTIFY _targetChanged FINAL)
    Q_PROPERTY(bool _present READ present NOTIFY _presentChanged FINAL)

  public:
    enum SearchBarValue { Collapsed, Expanded };
    Q_ENUM(SearchBarValue)

    explicit SearchBarState(QObject *parent = nullptr);

    int initialValue() const { return m_initialValue; }
    void setInitialValue(int value);
    QObject *animationSpecForExpand() const { return m_expand.spec; }
    void setAnimationSpecForExpand(QObject *spec);
    QObject *animationSpecForCollapse() const { return m_collapse.spec; }
    void setAnimationSpecForCollapse(QObject *spec);
    qreal progress() const { return qBound<qreal>(0, m_position, 1); }
    bool isAnimating() const { return m_motion.state() == QAbstractAnimation::Running; }
    int currentValue() const { return progress() <= 0.02 ? Collapsed : Expanded; }
    int targetValue() const { return m_target == 1 ? Expanded : Collapsed; }

    Q_INVOKABLE void animateToExpanded();
    Q_INVOKABLE void animateToCollapsed();
    Q_INVOKABLE void snapTo(qreal fraction);

    QQuickItem *bar() const { return m_bar; }
    void setBar(QQuickItem *bar);
    qreal position() const { return m_position; }
    qreal target() const { return m_target; }
    bool present() const { return m_present; }

    void classBegin() override { m_usesInitial = false; }
    void componentComplete() override;

  signals:
    void initialValueChanged();
    void animationSpecForExpandChanged();
    void animationSpecForCollapseChanged();
    void progressChanged();
    void isAnimatingChanged();
    void currentValueChanged();
    void targetValueChanged();
    void _barChanged();
    void _positionChanged();
    void _targetChanged();
    void _presentChanged();
    void _focusResults();

  private:
    struct Motion {
        QPointer<QObject> spec;
        QMetaObject::Connection destroyed;
        bool overridden = false;
    };

    void refreshMotion();
    void updateSpec(Motion &motion, QObject *spec, void (SearchBarState::*changed)());
    void animate(qreal to, QObject *spec);
    void setPosition(qreal position);
    void setTarget(qreal target);
    void updatePresent();

    int m_initialValue = Collapsed;
    bool m_usesInitial = true;
    Motion m_expand;
    Motion m_collapse;
    QPointer<QQuickItem> m_bar;
    QMetaObject::Connection m_barDestroyed;
    qreal m_position = 0;
    qreal m_target = 0;
    bool m_present = false;
    quint64 m_motionRequest = 0;
    QPropertyAnimation m_motion;
};

} // namespace md3e
