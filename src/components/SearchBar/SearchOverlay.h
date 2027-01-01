#pragma once

#include "SearchBar.h"
#include <QTimer>
#include <QVariantAnimation>

namespace md3e {

namespace message { class Popup; }
class HorizontalDivider;

class SearchOverlay : public SearchHost {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(QQmlComponent *content READ content WRITE setContent NOTIFY contentChanged REQUIRED FINAL)
    Q_PROPERTY(QObject *properties READ properties WRITE setProperties NOTIFY propertiesChanged FINAL)

  public:
    ~SearchOverlay() override;
    QQmlComponent *content() const { return m_content; }
    void setContent(QQmlComponent *component);
    QObject *properties() const { return m_properties; }
    void setProperties(QObject *properties);
    qreal shape() const { return m_shape; }
    void setShape(qreal value);
    void resetShape();
    qreal dropdownShape() const { return m_dropdown; }
    void setDropdownShape(qreal value);
    void resetDropdownShape();
    qreal dropdownGapSize() const { return m_gap; }
    void setDropdownGapSize(qreal value);
    void resetDropdownGapSize();
    QColor dropdownScrimColor() const { return m_scrim; }
    void setDropdownScrimColor(const QColor &color);
    void resetDropdownScrimColor();
    QRectF windowInsets() const { return m_insets; }
    void setWindowInsets(const QRectF &insets);

  signals:
    void contentChanged();
    void propertiesChanged();
    void shapeChanged();
    void dropdownShapeChanged();
    void dropdownGapSizeChanged();
    void dropdownScrimColorChanged();
    void windowInsetsChanged();

  protected:
    enum Variant { Connected, WithGap, FullScreen, Contained };
    explicit SearchOverlay(Variant variant, QQuickItem *parent);
    void componentComplete() override;
    bool eventFilter(QObject *watched, QEvent *event) override;

  private slots:
    void layout();

  private:
    void bindState();
    void bindBar();
    void refreshTokens();
    void syncVisibility();
    void loadSlots();
    void focusInput();
    void focusResults();
    void fadeResults();
    void animateOpacity();
    bool full() const { return m_variant == FullScreen || m_variant == Contained; }
    const Variant m_variant;
    QPointer<QQmlComponent> m_content;
    button::Reference<QObject> m_properties;
    QPointer<SearchBar> m_bar;
    message::Popup *const m_popup;
    message::Surface *const m_backdrop;
    message::Surface *const m_card;
    message::Surface *const m_header;
    message::Surface *const m_panel;
    ComponentSlot *const m_field;
    ComponentSlot *const m_results;
    HorizontalDivider *const m_divider;
    QList<QMetaObject::Connection> m_tracking;
    QTimer m_delay, m_focus;
    QVariantAnimation m_fade;
    qreal m_shape = 0, m_dropdown = 0, m_gap = 0;
    QColor m_scrim = Qt::transparent;
    QRectF m_insets;
    bool m_customShape = false, m_customDropdown = false, m_customGap = false, m_customScrim = false;
    bool m_layoutActive = false, m_downOutside = false;
};

} // namespace md3e
