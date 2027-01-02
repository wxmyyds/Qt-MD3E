#include "DropdownMenu.h"

namespace md3e {
using namespace message;

class MenuScrollState final : public QObject {
    Q_OBJECT
    Q_PROPERTY(qreal value MEMBER m_value NOTIFY valueChanged)
    Q_PROPERTY(qreal maxValue READ maxValue NOTIFY maxValueChanged)
    Q_PROPERTY(bool isScrollInProgress READ moving NOTIFY movingChanged)
  public:
    explicit MenuScrollState(Viewport *view) : QObject(view), m_view(view)
    {
        connect(view, &Viewport::extentChanged, this, &MenuScrollState::maxValueChanged);
        connect(view, &Viewport::movingChanged, this, &MenuScrollState::movingChanged);
    }
    qreal maxValue() const { return m_view->range(); }
    bool moving() const { return m_view->moving(); }
  signals:
    void valueChanged();
    void maxValueChanged();
    void movingChanged();
  private:
    Viewport *const m_view;
    qreal m_value = 0;
};

DropdownMenu::DropdownMenu(QQuickItem *parent) : MenuPopupBase(true, parent)
{
    m_border.update({});
    connect(this, &DropdownMenu::borderChanged, this, &DropdownMenu::refresh);
    m_provider->setHorizontalMargin(0);
    useScrollState(new MenuScrollState(m_view));
    refresh();
}

void DropdownMenu::setScrollState(QObject *state)
{
    if (m_scrollState == state)
        return;
    useScrollState(state);
    emit scrollStateChanged();
}

void DropdownMenu::styleSurface()
{
    if (!m_shapeSet && m_shape != metric("shapes.extraSmall")) {
        m_shape = metric("shapes.extraSmall");
        emit shapeChanged();
    }
    if (!m_containerColorSet && m_containerColor != palette()->surfaceContainer()) {
        m_containerColor = palette()->surfaceContainer();
        emit containerColorChanged();
    }
    if (!m_tonalElevationSet && m_tonalElevation != metric("elevation.level0")) {
        m_tonalElevation = metric("elevation.level0");
        emit tonalElevationChanged();
    }
    if (!m_shadowElevationSet && m_shadowElevation != metric("elevation.level2")) {
        m_shadowElevation = metric("elevation.level2");
        emit shadowElevationChanged();
    }
    m_provider->setOffset(m_offset);
    m_surface->setFill(m_containerColor, m_tonalElevation, m_shadowElevation, palette()->shadow());
    m_surface->setRadius(m_shape);
    m_surface->setBorder(border());
}
} // namespace md3e

#include "DropdownMenu.moc"
