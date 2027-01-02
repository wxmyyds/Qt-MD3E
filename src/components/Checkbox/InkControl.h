#pragma once

#include <QAccessible>
#include <QJSValue>
#include <QPointer>
#include <QQuickItem>
#include <QTimer>
#include <QtQml/qqmlregistration.h>
#include <array>

namespace md3e {

class InkControl;
class RippleEffect;
class StateLayer;

// Separate the input target from the focus scope and its decorative children.
// Passive indicators never take a grab or a tab stop from the enclosing row.
class InkInput final : public QQuickItem {
    Q_OBJECT
    Q_PROPERTY(bool checked READ checked NOTIFY checkedChanged)
    Q_PROPERTY(bool down READ down NOTIFY interactionChanged)
    Q_PROPERTY(bool pressed READ down NOTIFY interactionChanged)
    Q_PROPERTY(bool hovered READ hovered NOTIFY interactionChanged)
    Q_PROPERTY(bool visualFocus READ visualFocus NOTIFY interactionChanged)

  public:
    explicit InkInput(InkControl *owner);
    bool checked() const { return m_checked; }
    void setChecked(bool value);
    bool down() const { return m_down; }
    bool hovered() const { return m_hover; }
    bool visualFocus() const { return m_keyboard && hasActiveFocus(); }
    void configure(bool interactive);
    void cancel();

  public slots:
    void click();

  signals:
    void checkedChanged();
    void interactionChanged();

  protected:
    void mousePressEvent(QMouseEvent *event) override;
    void mouseMoveEvent(QMouseEvent *event) override;
    void mouseReleaseEvent(QMouseEvent *event) override;
    void mouseUngrabEvent() override;
    void touchEvent(QTouchEvent *event) override;
    void touchUngrabEvent() override;
    void hoverEnterEvent(QHoverEvent *event) override;
    void hoverLeaveEvent(QHoverEvent *event) override;
    void focusInEvent(QFocusEvent *event) override;
    void focusOutEvent(QFocusEvent *event) override;
    void keyPressEvent(QKeyEvent *event) override;
    void keyReleaseEvent(QKeyEvent *event) override;

  private:
    enum Device { None, Mouse, Touch, Space, Program };
    bool start(Device device, const QPointF &point);
    void moveTo(const QPointF &point);
    void finish(bool inside);
    InkControl *const m_owner;
    QTimer m_hold;
    QPointF m_start;
    Device m_device = None;
    int m_touchId = -1;
    bool m_keyboard = false;
    bool m_hover = false;
    bool m_down = false;
    bool m_checked = false;
    bool m_held = false;
};

class InkControl : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QObject *interactionSource READ interactionSource WRITE setInteractionSource NOTIFY interactionSourceChanged FINAL)
    Q_PROPERTY(bool _interactive READ interactive NOTIFY interactiveChanged FINAL)
    Q_PROPERTY(bool _hovered READ hovered NOTIFY interactionChanged FINAL)
    Q_PROPERTY(bool _focused READ focused NOTIFY interactionChanged FINAL)
    Q_PROPERTY(bool _pressed READ pressed NOTIFY interactionChanged FINAL)
    Q_PROPERTY(bool _dragged READ dragged NOTIFY interactionChanged FINAL)
    Q_PROPERTY(bool _rtl READ mirrored NOTIFY mirroredChanged FINAL)

  public:
    ~InkControl() override;
    QObject *interactionSource() const { return m_source; }
    void setInteractionSource(QObject *value);
    bool interactive() const { return m_interactive; }
    bool hovered() const { return m_interaction[0]; }
    bool focused() const { return m_interaction[1]; }
    bool pressed() const { return m_interaction[2]; }
    bool dragged() const { return m_interaction[3]; }
    bool mirrored() const { return m_mirrored; }

  signals:
    void interactionSourceChanged();
    void interactionChanged();
    void interactiveChanged();
    void mirroredChanged();

  protected:
    explicit InkControl(const QString &name, QQuickItem *parent);
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &previous) override;
    void setInteractive(bool active);
    void setMetrics(const QSizeF &implicitSize, const QSizeF &minimum, bool fillWidth = false);
    void setSemantics(QAccessible::Role role, bool checked = false, bool mixed = false,
                      QAccessible::Role passiveRole = QAccessible::NoRole,
                      const QString &name = {}, const QString &description = {});
    void observe(QObject *object);
    void unobserve(QObject *object);
    void invoke(const QJSValue &callback, const QJSValueList &args = {});
    static QQuickItem *load(QQmlComponent *component, QQuickItem *parent);
    static void center(QQuickItem *item, QQuickItem *parent, qreal diameter);
    void setIndicatorFeedback(QQuickItem *parent, qreal size, const QColor &color);
    virtual void updateVisuals() = 0;
    virtual void activate() = 0;
    virtual bool handleKey(QKeyEvent *) { return false; }
    virtual bool handleMove(qreal, qreal) { return false; }
    virtual void endMove(bool) {}
    virtual bool hasLongPress() const { return false; }
    virtual void longPress() {}

    InkInput *const m_input;
    StateLayer *const m_layer;
    RippleEffect *const m_ripple;

  protected slots:
    void refresh();

  private slots:
    void updateMirroring();
    void syncInteraction();
    void sourceValueChanged();

  private:
    friend class InkInput;
    void detachSource();
    void attachSource();
    void publish();
    QSizeF m_minimum;
    QPointer<QObject> m_source;
    QList<QMetaObject::Connection> m_sourceLinks;
    std::array<QVariant, 3> m_previous;
    std::array<bool, 4> m_interaction{};
    bool m_interactive = false;
    bool m_mirrored = false;
    bool m_syncing = false;
    bool m_publishing = false;
};

} // namespace md3e
