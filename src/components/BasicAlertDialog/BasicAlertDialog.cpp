#include "BasicAlertDialog.h"

namespace md3e {
BasicAlertDialog::BasicAlertDialog(QQuickItem *parent) : DialogOverlay(false, parent)
{
    connect(m_popup->contentItem(), &QQuickItem::childrenRectChanged, this, &BasicAlertDialog::refresh);
}

QSizeF BasicAlertDialog::layout(qreal maximumWidth)
{
    const auto size = m_popup->contentItem()->childrenRect().size();
    return {qBound<qreal>(280, size.width(), maximumWidth), size.height()};
}
} // namespace md3e
