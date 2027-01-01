#include "SheetPopup.h"

#include "SheetHost.h"
#include "../Button/ButtonDrawing.h"

#include <QMouseEvent>
#include <QPainter>
#include <QQuickPaintedItem>

namespace md3e {

class SheetScrim final : public QQuickPaintedItem {
    Q_OBJECT
    Q_PROPERTY(QColor color READ color NOTIFY colorChanged)
  public:
    SheetScrim(SheetHost *owner, QQuickItem *parent) : QQuickPaintedItem(parent), m_owner(owner)
    {
        setObjectName(QStringLiteral("sheetScrim"));
        setAcceptedMouseButtons(Qt::AllButtons);
        setAcceptHoverEvents(true);
        setOpacity(0);
    }
    QColor color() const { return m_color; }
    void setColor(QColor value)
    {
        if (m_color == value) return;
        m_color = value;
        update();
        emit colorChanged();
    }
    void paint(QPainter *painter) override { painter->fillRect(boundingRect(), m_color); }
  signals:
    void colorChanged();
  protected:
    void wheelEvent(QWheelEvent *event) override { event->accept(); }
    void mousePressEvent(QMouseEvent *event) override { event->accept(); }
    void mouseReleaseEvent(QMouseEvent *event) override
    {
        event->accept();
        const auto *policy = m_owner->properties();
        if (event->button() == Qt::LeftButton && contains(event->position())
            && (!policy || policy->shouldDismissOnClickOutside()) && m_owner->sheetState())
            m_owner->sheetState()->dismiss();
    }
  private:
    SheetHost *const m_owner;
    QColor m_color;
};

SheetPopup::SheetPopup(SheetHost *owner, bool modal)
    : QQuickItem(owner), m_owner(owner), m_scrim(modal ? new SheetScrim(owner, this) : nullptr)
{
    setClip(true);
    if (modal) {
        setObjectName(QStringLiteral("sheetPopup"));
        setFlag(ItemIsFocusScope);
        setVisible(false);
        connect(&m_fade, &QVariantAnimation::valueChanged, this, [this](const QVariant &value) {
            m_scrim->setOpacity(value.toReal());
        });
    }
}

void SheetPopup::attach(QQuickItem *root)
{
    if (!m_scrim) return;
    setParentItem(root);
    if (root) setZ(1);
}

void SheetPopup::configure(const QSizeF &size, QColor color, bool entered)
{
    setSize(size);
    if (!m_scrim) return;
    m_scrim->setSize(size);
    m_scrim->setColor(color);
    if (m_entered == entered) return;
    m_entered = entered;
    m_fade.stop();
    auto *motion = m_owner->spec()->property("scrimMotion").value<QObject *>();
    button::animate(m_fade, motion, m_scrim->opacity(), entered ? 1.0 : 0.0);
}

void SheetPopup::raise()
{
    if (auto *root = parentItem()) {
        const auto items = root->childItems();
        if (!items.isEmpty() && items.last() != this)
            stackAfter(items.last());
    }
    setVisible(true);
}

bool SheetPopup::topmost() const
{
    if (!parentItem()) return false;
    const auto siblings = parentItem()->childItems();
    for (auto i = siblings.crbegin(); i != siblings.crend(); ++i) {
        auto *other = qobject_cast<SheetPopup *>(*i);
        if (other && other->m_scrim && other->isVisible()) return other == this;
    }
    return true;
}

} // namespace md3e

#include "SheetPopup.moc"
