#pragma once

#include "AppBarScrollState.h"
#include "../Button/ButtonReference.h"
#include <QPointer>
#include <QQmlParserStatus>
#include <QQuickItem>
#include <QVariantAnimation>

namespace md3e {

class AppBarScrollBehavior : public QObject, public QQmlParserStatus {
    Q_OBJECT
    QML_ANONYMOUS
    Q_INTERFACES(QQmlParserStatus)
    Q_PROPERTY(QQuickItem *flickable READ flickable WRITE setFlickable NOTIFY flickableChanged FINAL)
    Q_PROPERTY(bool canScroll READ canScroll WRITE setCanScroll NOTIFY canScrollChanged FINAL)
    Q_PROPERTY(bool reverseLayout READ reverseLayout WRITE setReverseLayout NOTIFY reverseLayoutChanged FINAL)
    Q_PROPERTY(QObject *snapAnimationSpec READ snapAnimationSpec WRITE setSnapAnimationSpec NOTIFY snapAnimationSpecChanged FINAL)
    Q_PROPERTY(AppBarScrollState *_barState READ barState NOTIFY barStateChanged FINAL)
    Q_PROPERTY(QObject *_snap READ snap CONSTANT FINAL)
    Q_PROPERTY(qreal _limit READ limit WRITE setLimit NOTIFY limitChanged FINAL)
    Q_PROPERTY(qreal _offset READ offset NOTIFY offsetChanged FINAL)
    Q_PROPERTY(bool _scrolled READ scrolled NOTIFY scrolledChanged FINAL)
    Q_PROPERTY(bool _draggable READ draggable NOTIFY draggableChanged FINAL)

  public:
    enum Mode { Pinned, EnterAlways, ExitUntilCollapsed };
    Q_ENUM(Mode)
    explicit AppBarScrollBehavior(QObject *parent = nullptr);
    QQuickItem *flickable() const { return m_view; }
    void setFlickable(QQuickItem *view);
    bool canScroll() const { return m_canScroll; }
    void setCanScroll(bool canScroll);
    bool reverseLayout() const { return m_reverse; }
    void setReverseLayout(bool reverse);
    QObject *snapAnimationSpec() const { return m_spec; }
    void setSnapAnimationSpec(QObject *spec);
    AppBarScrollState *barState() const { return m_state; }
    void setBarState(AppBarScrollState *state);
    bool isPinned() const { return m_mode == Pinned; }
    qreal limit() const { return m_limit; }
    void setLimit(qreal limit);
    qreal offset() const { return m_state && !isPinned() ? m_state->position() : 0; }
    bool scrolled() const { return m_state && m_state->overlap() > 0.01; }
    bool draggable() const { return m_canScroll && !isPinned() && m_limit < 0 && m_state; }
    QObject *snap() { return &m_snap; }
    void classBegin() override { m_ready = false; }
    void componentComplete() override;

  public slots:
    void stop();
    void _settle();

  signals:
    void flickableChanged();
    void canScrollChanged();
    void reverseLayoutChanged();
    void snapAnimationSpecChanged();
    void barStateChanged();
    void limitChanged();
    void offsetChanged();
    void scrolledChanged();
    void draggableChanged();

  protected:
    explicit AppBarScrollBehavior(Mode mode, QObject *spec, bool requireSnap, QObject *parent);

  private slots:
    void scroll();

  private:
    friend class BarItem;
    // A Loader can attach the replacement before destroying its old bar.
    QPointer<QQuickItem> m_bar;
    qreal distance() const;
    void attach();
    void publish();
    const Mode m_mode;
    const bool m_requireSnap;
    QPointer<QQuickItem> m_view;
    button::Reference<AppBarScrollState> m_state;
    QPointer<QObject> m_spec;
    QVariantAnimation m_snap;
    qreal m_limit = 0;
    qreal m_lastOffset = 0;
    bool m_lastScrolled = false;
    bool m_lastDraggable = false;
    bool m_canScroll = true;
    bool m_reverse = false;
    bool m_measured = false;
    bool m_ready = true;
};

} // namespace md3e
