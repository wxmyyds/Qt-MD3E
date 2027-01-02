#pragma once

#include "../SheetValue/SheetValue.h"

#include <QJSValue>
#include <QPointer>
#include <QQmlParserStatus>
#include <QVariantAnimation>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class SheetState : public QObject, public QQmlParserStatus {
    Q_OBJECT
    QML_ELEMENT
    Q_INTERFACES(QQmlParserStatus)
    Q_PROPERTY(int initialValue READ initialValue WRITE setInitialValue NOTIFY initialValueChanged FINAL)
    Q_PROPERTY(QVariantList enabledValues READ enabledValues WRITE setEnabledValues NOTIFY enabledValuesChanged FINAL)
    Q_PROPERTY(QJSValue confirmValueChange READ confirmValueChange WRITE setConfirmValueChange NOTIFY confirmValueChangeChanged FINAL)
    Q_PROPERTY(int currentValue READ currentValue NOTIFY currentValueChanged FINAL)
    Q_PROPERTY(int targetValue READ targetValue NOTIFY targetValueChanged FINAL)
    Q_PROPERTY(bool isVisible READ isVisible NOTIFY isVisibleChanged FINAL)
    Q_PROPERTY(bool isAnimationRunning READ isAnimationRunning NOTIFY isAnimationRunningChanged FINAL)
    Q_PROPERTY(bool hasExpandedState READ hasExpandedState NOTIFY hasExpandedStateChanged FINAL)
    Q_PROPERTY(bool hasPartiallyExpandedState READ hasPartiallyExpandedState NOTIFY hasPartiallyExpandedStateChanged FINAL)
    Q_PROPERTY(qreal _extent READ extent NOTIFY frameChanged FINAL)
    Q_PROPERTY(bool _present READ present NOTIFY frameChanged FINAL)
    Q_PROPERTY(bool _dragging READ dragging NOTIFY frameChanged FINAL)
  public:
    explicit SheetState(QObject *parent = nullptr);
    int initialValue() const { return m_initial; }
    void setInitialValue(int value);
    QVariantList enabledValues() const { return m_enabled; }
    void setEnabledValues(const QVariantList &values);
    QJSValue confirmValueChange() const;
    void setConfirmValueChange(const QJSValue &callback);
    int currentValue() const { return m_current; }
    int targetValue() const { return m_target; }
    bool isVisible() const { return m_current != SheetValue::Hidden; }
    bool isAnimationRunning() const { return m_motion.state() == QAbstractAnimation::Running; }
    bool hasExpandedState() const { return m_max > 0; }
    bool hasPartiallyExpandedState() const { return hasExpandedState() && allowsPartial(); }
    Q_INVOKABLE qreal requireOffset() const;
    Q_INVOKABLE void show();
    Q_INVOKABLE void expand();
    Q_INVOKABLE void partialExpand();
    Q_INVOKABLE void hide();

    // Geometry and input are supplied by the attached sheet, not by QML bindings.
    void attach(QObject *host, bool horizontal);
    void detach(QObject *host);
    void measure(qreal span, qreal maximum);
    qreal extent() const { return qBound<qreal>(0, m_position, m_max); }
    bool present() const;
    bool dragging() const { return m_dragging; }
    void back();
    void toggle();
    void dismiss();
    void beginDrag();
    void dragTo(qreal extent);
    void cancelDrag();
    void settle(qreal velocity);

  signals:
    void initialValueChanged();
    void enabledValuesChanged();
    void confirmValueChangeChanged();
    void currentValueChanged();
    void targetValueChanged();
    void isVisibleChanged();
    void isAnimationRunningChanged();
    void hasExpandedStateChanged();
    void hasPartiallyExpandedStateChanged();
    void frameChanged();
    void dismissed();

  protected:
    void classBegin() override {}
    void componentComplete() override;

  private:
    bool initialize();
    void fail(const QString &message) const;
    bool allowsPartial() const;
    bool distinct() const { return hasPartiallyExpandedState() && partial() < m_max; }
    qreal partial() const { return allowsPartial() ? qMin(m_max, m_span / 2) : 0; }
    qreal anchor(int value) const;
    int candidate(qreal velocity) const;
    void setTarget(int value);
    void request(int value, bool user, bool spatial);
    void move(int value, bool user, bool spatial);
    void finish();
    void reanchor();
    void notifyAnchors(bool expanded, bool partial);

    QPointer<QObject> m_host;
    QVariantList m_enabled{int(SheetValue::Hidden), int(SheetValue::PartiallyExpanded), int(SheetValue::Expanded)};
    int m_initial = SheetValue::Hidden, m_current = SheetValue::Hidden, m_target = SheetValue::Hidden;
    int m_origin = SheetValue::Hidden;
    QJSValue m_confirm;
    mutable QJSValue m_accept;
    bool m_ready = false, m_horizontal = false, m_dragging = false, m_dismiss = false;
    qreal m_span = 0, m_max = 0, m_position = 0;
    QVariantAnimation m_motion;
};

} // namespace md3e
