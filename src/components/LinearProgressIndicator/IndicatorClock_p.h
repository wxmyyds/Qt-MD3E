#pragma once

#include <QAbstractAnimation>

namespace md3e {

template<typename Indicator> class IndicatorClock final : public QAbstractAnimation {
  public:
    explicit IndicatorClock(Indicator *item) : QAbstractAnimation(item), m_item(item) {}
    int duration() const override { return -1; }

  private:
    void updateCurrentTime(int now) override
    {
        const int delta = now - m_previous;
        m_previous = now;
        if (delta > 0)
            m_item->advance(delta);
    }

    Indicator *const m_item;
    int m_previous = 0;
};

} // namespace md3e
