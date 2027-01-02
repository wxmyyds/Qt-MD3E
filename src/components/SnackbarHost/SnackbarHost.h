#pragma once

#include "../SnackbarHostState/SnackbarHostState.h"

#include <QQmlComponent>
#include <QQuickItem>
#include <QtQml/qqmlregistration.h>

class QParallelAnimationGroup;
class QPropertyAnimation;
class QTimer;

namespace md3e {

class SnackbarHost : public QQuickItem {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(SnackbarHostState *hostState READ hostState WRITE setHostState NOTIFY hostStateChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *snackbar READ snackbar WRITE setSnackbar NOTIFY snackbarChanged FINAL)

  public:
    explicit SnackbarHost(QQuickItem *parent = nullptr);
    ~SnackbarHost() override;

    SnackbarHostState *hostState() const { return m_state; }
    void setHostState(SnackbarHostState *state);
    QQmlComponent *snackbar();
    void setSnackbar(QQmlComponent *snackbar);

  signals:
    void hostStateChanged();
    void snackbarChanged();

  protected:
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &previous) override;
    void keyPressEvent(QKeyEvent *event) override;

  private:
    void updateMetrics();
    void layoutFrame();
    void rememberFocus();
    bool canPresent() const;
    void refresh();
    void present();
    QQuickItem *createDelegate(SnackbarData *data);
    void animate(bool entering);
    void finishTransition();
    void updateAccessibility();

    QPointer<SnackbarHostState> m_state;
    QPointer<QQmlComponent> m_delegate;
    QPointer<QQmlComponent> m_defaultComponent;
    SnackbarHostState::RequestPtr m_presented;
    QPointer<QQuickItem> m_item;
    QPointer<QQuickItem> m_opener;
    QQuickItem *const m_frame;
    QTimer *const m_timeout;
    QParallelAnimationGroup *const m_transition;
    QPropertyAnimation *const m_fade;
    QPropertyAnimation *const m_scale;
    QMetaObject::Connection m_focusConnection;
    QMetaObject::Connection m_visibilityConnection;
    qreal m_margin = 0;
    qreal m_maximumWidth = 0;
    qreal m_hiddenScale = 0;
    bool m_default = true;
    bool m_delegateChanged = false;
    bool m_scheduled = false;
    bool m_closing = false;
};

} // namespace md3e
