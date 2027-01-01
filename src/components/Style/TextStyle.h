#pragma once

#include <QFont>
#include <QPointer>

namespace md3e::style {

// Keep the caller's fields separate from the token values we wrote last time.
class TextStyle {
  public:
    void apply(QObject *item, const QFont &tokens);

  private:
    QPointer<QObject> m_target;
    QFont m_previous;
    uint m_overrides = 0;
};

} // namespace md3e::style
