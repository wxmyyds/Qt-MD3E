#pragma once

#include "../TopAppBar/BarItem.h"

namespace md3e {

class ToolbarNavigation : public BarItem {
    Q_OBJECT
    QML_ANONYMOUS

  protected:
    explicit ToolbarNavigation(QQuickItem *parent, bool vertical = false);
    ~ToolbarNavigation() override;
    void setTargets(const QList<QQuickItem *> &targets, QQuickItem *fallback);
    void expose(QQuickItem *group, bool available);
    void keyPressEvent(QKeyEvent *event) override;

  private:
    void trackWindow(QQuickWindow *window);
    void reconcile();
    void releaseControl(QQuickItem *control, bool restore);
    QList<QQuickItem *> controls() const;
    bool exposed(QQuickItem *item) const;
    QMetaObject::Connection m_focusConnection;
    QPointer<QQuickItem> m_previous;
    QList<QQuickItem *> m_targets;
    QQuickItem *m_fallback = nullptr;
    QSet<QQuickItem *> m_hidden;
    struct IgnoredControl {
        bool previous = false;
        QList<QMetaObject::Connection> connections;
    };
    QHash<QQuickItem *, IgnoredControl> m_ignored;
    const bool m_vertical;
    bool m_keyboard = false;
    bool m_reconcilePending = false;
};

} // namespace md3e
