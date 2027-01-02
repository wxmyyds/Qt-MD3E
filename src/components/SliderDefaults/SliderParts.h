#pragma once

#include "../Button/ButtonReference.h"

#include "../SliderColors/SliderColors.h"
#include <QPointer>
#include <QQuickItem>

namespace md3e {

// Common strongly typed palette for controls, tracks and independently
// supplied thumbs. A caller's palette never becomes the item's child.
class SliderPart : public QQuickItem {
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(SliderColors *colors READ colors WRITE setColors NOTIFY colorsChanged FINAL)
    Q_PROPERTY(int sliderSize READ sliderSize WRITE setSliderSize NOTIFY sliderSizeChanged FINAL)

  public:
    SliderColors *colors() const;
    void setColors(SliderColors *colors);
    int sliderSize() const { return m_size; }
    void setSliderSize(int size);

  signals:
    void sliderSizeChanged();
    void colorsChanged();
    void paletteChanged();

  protected:
    explicit SliderPart(QQuickItem *parent);

  private:
    int m_size = 0;
    button::Reference<SliderColors> m_colors;
};

} // namespace md3e
