#pragma once

#include "../DropdownMenu/DropdownMenu.h"

namespace md3e {

class ButtonGroup;
class ButtonGroupEntry;

class ButtonGroupMenu final : public DropdownMenu {
  public:
    ButtonGroupMenu(ButtonGroup *group, QQuickItem *anchor);
    void setSources(const QList<QPointer<QQuickItem>> &sources);

  private:
    void dismissMenu();
    ButtonGroup *const m_group;
    QList<ButtonGroupEntry *> m_entries;
    QList<QPointer<QQuickItem>> m_sources;
};

} // namespace md3e
