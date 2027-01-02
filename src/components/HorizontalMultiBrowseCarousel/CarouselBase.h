#pragma once

#include "../CarouselState/CarouselState.h"

#include <QAbstractAnimation>
#include <QMap>
#include <QPointer>
#include <QQmlComponent>
#include <QQuickItem>
#include <QTimer>

namespace md3e {

class CarouselSlot;

class CarouselBase : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(CarouselState *state READ carouselState WRITE setCarouselState NOTIFY carouselStateChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *content READ content WRITE setContent NOTIFY contentChanged REQUIRED FINAL)
    Q_PROPERTY(qreal itemSpacing READ itemSpacing WRITE setItemSpacing RESET resetItemSpacing NOTIFY itemSpacingChanged FINAL)
    Q_PROPERTY(QString flingBehavior READ flingBehavior WRITE setFlingBehavior NOTIFY flingBehaviorChanged FINAL)
    Q_PROPERTY(bool userScrollEnabled READ userScrollEnabled WRITE setUserScrollEnabled NOTIFY userScrollEnabledChanged FINAL)
    Q_PROPERTY(QVariant contentPadding READ contentPadding WRITE setContentPadding NOTIFY contentPaddingChanged FINAL)
    Q_PROPERTY(QVariantMap _arrangement READ arrangement NOTIFY arrangementChanged FINAL)
    Q_PROPERTY(qreal _step READ step NOTIFY arrangementChanged FINAL)
    Q_PROPERTY(qreal _maxScroll READ maxScroll NOTIFY arrangementChanged FINAL)
    Q_PROPERTY(qreal _scrollOffset READ scrollOffset NOTIFY scrollOffsetChanged FINAL)

  public:
    ~CarouselBase() override;
    CarouselState *carouselState() const { return m_state; }
    void setCarouselState(CarouselState *state);
    QQmlComponent *content() const { return m_content; }
    void setContent(QQmlComponent *content);
    qreal itemSpacing() const { return m_spacing; }
    void setItemSpacing(qreal value);
    void resetItemSpacing();
    QString flingBehavior() const { return m_fling; }
    void setFlingBehavior(const QString &value);
    bool userScrollEnabled() const { return m_scrollEnabled; }
    void setUserScrollEnabled(bool value);
    QVariant contentPadding() const { return m_padding; }
    void setContentPadding(const QVariant &value);
    qreal preferredItemWidth() const { return m_preferred; }
    void setPreferredItemWidth(qreal value);
    qreal minSmallItemWidth() const { return m_minSmall; }
    void setMinSmallItemWidth(qreal value);
    void resetMinSmallItemWidth();
    qreal maxSmallItemWidth() const { return m_maxSmall; }
    void setMaxSmallItemWidth(qreal value);
    void resetMaxSmallItemWidth();
    QVariantMap arrangement() const;
    qreal step() const { return m_step; }
    qreal maxScroll() const { return m_maxScroll; }
    qreal scrollOffset() const { return m_offset; }
    Q_INVOKABLE QVariantMap _itemMetrics(int index) const;

  signals:
    void carouselStateChanged();
    void contentChanged();
    void itemSpacingChanged();
    void flingBehaviorChanged();
    void userScrollEnabledChanged();
    void contentPaddingChanged();
    void preferredItemWidthChanged();
    void minSmallItemWidthChanged();
    void maxSmallItemWidthChanged();
    void arrangementChanged();
    void scrollOffsetChanged();

  protected:
    enum Mode { MultiBrowse, CenteredHero, Uncontained };
    explicit CarouselBase(Mode mode, QQuickItem *parent);
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;
    void keyPressEvent(QKeyEvent *event) override;
    void mousePressEvent(QMouseEvent *event) override;
    void mouseMoveEvent(QMouseEvent *event) override;
    void mouseReleaseEvent(QMouseEvent *event) override;
    void mouseUngrabEvent() override;
    bool childMouseEventFilter(QQuickItem *child, QEvent *event) override;
    void wheelEvent(QWheelEvent *event) override;

  private slots:
    void updateMirror();
    void updatePadding();

  private:
    struct Arrangement {
        qreal large = 1, medium = 0, small = 0;
        int largeCount = 1, mediumCount = 0, smallCount = 0;
    };
    struct Line { qreal x, size; };
    struct Row { QList<Line> lines; qreal shift = 0, end = 0; };
    Arrangement fitItems(qreal width) const;
    void refreshTokens();
    void observeProvider();
    void layout();
    qreal offsetAt(int stop) const;
    qreal pageAt(qreal offset) const;
    int stopForItem(int item) const;
    int itemAt(int stop) const;
    Line line(int row, int index) const;
    Line metrics(int index) const;
    void updateDelegates();
    void updateWindow();
    void sync();
    void focusCurrent();
    void positionAt(int item, bool animated);
    void setOffset(qreal offset);
    void settle(qreal destination, qreal speed, bool animated = true);
    void tick(int time);
    void interrupt();
    void handleDisabled();
    bool interactive() const;
    bool press(const QPointF &point, quint64 time);
    bool move(const QPointF &point, quint64 time);
    void release(quint64 time);

    const Mode m_mode;
    QPointer<CarouselState> m_state;
    QPointer<QQmlComponent> m_content;
    QMetaObject::Connection m_frameConnection;
    QQuickItem *const m_view;
    QMap<int, QQuickItem *> m_slots;
    QString m_fling;
    QVariant m_padding;
    QMetaObject::Connection m_paddingDestroyed;
    QMarginsF m_insets;
    qreal m_spacing = 0, m_minSmall = 0, m_maxSmall = 0, m_preferred = -1;
    qreal m_defaultWidth = 0, m_defaultHeight = 0, m_anchor = 0;
    bool m_spacingOverride = false, m_minOverride = false, m_maxOverride = false;
    bool m_updatingDelegates = false, m_delegatesDirty = false, m_resetDelegates = false;
    bool m_rtl = false, m_scrollEnabled = true, m_layoutActive = false, m_layoutDirty = false;
    int m_count = 0, m_center = 0, m_run = 0, m_last = 0, m_requested = -1;
    Arrangement m_arrangement;
    QList<Row> m_rows;
    qreal m_step = 1, m_maxScroll = 0, m_offset = 0, m_page = 0;
    qreal m_destination = 0, m_speed = 0, m_remainder = 0;
    class Motion : public QAbstractAnimation {
      public:
        explicit Motion(CarouselBase *owner) : m_owner(owner) {}
        int duration() const override { return -1; }
      private:
        void updateCurrentTime(int time) override { m_owner->tick(time); }
        CarouselBase *const m_owner;
    } m_animation{this};
    QTimer m_wheelEnd;
    int m_previousTime = 0;
    Qt::FocusReason m_focusReason = Qt::OtherFocusReason;
    bool m_flicking = false, m_pressed = false, m_dragging = false, m_interrupted = false;
    QPointF m_origin;
    qreal m_originOffset = 0, m_lastX = 0, m_velocity = 0;
    quint64 m_lastTime = 0;
};

} // namespace md3e
