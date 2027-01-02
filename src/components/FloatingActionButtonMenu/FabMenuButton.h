#pragma once

#include "../Button/ButtonInput.h"

namespace md3e {

// Both controls have an outer layout box and an independently sized input
// surface. The latter alone owns focus, interaction and accessibility actions.
class FabMenuButton final : public ButtonInput {
    Q_OBJECT
    Q_PROPERTY(QQuickItem *contentItem READ contentItem CONSTANT FINAL)

  public:
    explicit FabMenuButton(QQuickItem *host, const QString &name);
    void bind(QAccessible::Role role);
    void setSource(QObject *source);
    void setChecked(bool checked);
    void setLabel(const QString &label);
    QQuickItem *contentItem() const { return m_content; }
    void setContentItem(QQuickItem *item) { m_content = item; }

  private slots:
    void updateName();
    void activate() { click(); }

  private:
    QQuickItem *const m_host;
    QQuickItem *m_content = nullptr;
    QString m_label;
};

} // namespace md3e
