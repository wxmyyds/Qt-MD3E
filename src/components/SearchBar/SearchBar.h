#pragma once

#include "../Button/ButtonReference.h"
#include "../SearchBarState/SearchBarState.h"
#include "../SearchBarColors/SearchBarColors.h"
#include <QQmlComponent>

namespace md3e {

namespace message { class Surface; }
class ComponentSlot;

class SearchHost : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(SearchBarState *state READ searchState WRITE setSearchState NOTIFY searchStateChanged REQUIRED FINAL)
    Q_PROPERTY(QQmlComponent *inputField READ inputField WRITE setInputField NOTIFY inputFieldChanged REQUIRED FINAL)
    Q_PROPERTY(SearchBarColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(qreal tonalElevation READ tonalElevation WRITE setTonalElevation NOTIFY tonalElevationChanged FINAL)
    Q_PROPERTY(qreal shadowElevation READ shadowElevation WRITE setShadowElevation NOTIFY shadowElevationChanged FINAL)

  public:
    SearchBarState *searchState() const { return m_state; }
    void setSearchState(SearchBarState *state);
    QQmlComponent *inputField() const { return m_input; }
    void setInputField(QQmlComponent *component);
    SearchBarColors *colors() const { return m_colors; }
    void setColors(SearchBarColors *colors);
    qreal tonalElevation() const { return m_tone; }
    void setTonalElevation(qreal value);
    qreal shadowElevation() const { return m_shadow; }
    void setShadowElevation(qreal value);

  signals:
    void searchStateChanged();
    void inputFieldChanged();
    void colorsChanged();
    void tonalElevationChanged();
    void shadowElevationChanged();
    void appearanceChanged();

  protected:
    explicit SearchHost(bool contained, QQuickItem *parent);
    button::Reference<SearchBarState> m_state;
    QPointer<QQmlComponent> m_input;
    button::Reference<SearchBarColors> m_colors;
    qreal m_tone = 0, m_shadow = 0;
};

class SearchBar : public SearchHost {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal shape READ shape WRITE setShape RESET resetShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(bool _available READ available NOTIFY availableChanged FINAL)

  public:
    explicit SearchBar(QQuickItem *parent = nullptr);
    ~SearchBar() override;
    qreal shape() const { return m_shape; }
    void setShape(qreal value);
    void resetShape();
    bool available() const { return m_available; }
    Q_INVOKABLE void _restoreFocus();
    void setMaximumWidth(qreal value);

  signals:
    void shapeChanged();
    void availableChanged();

  protected:
    void componentComplete() override;
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;

  private slots:
    void layout();
    void maximumWidthChanged();

  private:
    void refresh();
    void bindState();
    void updateInput();
    void updateAvailable();
    message::Surface *const m_surface;
    ComponentSlot *const m_field;
    QPointer<SearchBarState> m_bound;
    QMetaObject::Connection m_enabledConnection;
    qreal m_shape = 0, m_maximum = 0;
    bool m_available = false, m_customShape = false, m_customMaximum = false;
};

} // namespace md3e
