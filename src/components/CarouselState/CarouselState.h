#pragma once

#include <QJSValue>
#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class CarouselState : public QObject {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(int initialItem READ initialItem WRITE setInitialItem NOTIFY initialItemChanged FINAL)
    Q_PROPERTY(QJSValue itemCount READ itemCount WRITE setItemCount NOTIFY itemCountChanged FINAL)
    Q_PROPERTY(int currentItem READ currentItem NOTIFY currentItemChanged FINAL)
    Q_PROPERTY(qreal currentItemOffsetFraction READ currentItemOffsetFraction NOTIFY currentItemOffsetFractionChanged FINAL)
    Q_PROPERTY(bool isScrollInProgress READ isScrollInProgress NOTIFY isScrollInProgressChanged FINAL)

    Q_PROPERTY(int _count READ count NOTIFY _countChanged FINAL)
    Q_PROPERTY(int _currentItem READ requestedItem WRITE setCurrentItem NOTIFY _currentItemChanged FINAL)
    Q_PROPERTY(qreal _offsetFraction READ currentItemOffsetFraction WRITE setOffsetFraction NOTIFY currentItemOffsetFractionChanged FINAL)
    Q_PROPERTY(bool _scrolling READ isScrollInProgress WRITE setScrolling NOTIFY isScrollInProgressChanged FINAL)

  public:
    explicit CarouselState(QObject *parent = nullptr) : QObject(parent) {}

    int initialItem() const { return m_initialItem; }
    void setInitialItem(int item);
    QJSValue itemCount() const { return m_itemCount; }
    void setItemCount(const QJSValue &itemCount);
    int currentItem() const;
    qreal currentItemOffsetFraction() const { return m_offsetFraction; }
    bool isScrollInProgress() const { return m_scrolling; }

    Q_INVOKABLE void scrollToItem(qreal item);
    Q_INVOKABLE void animateScrollToItem(qreal item);

    int count() const;
    int requestedItem() const { return m_currentItem; }
    void setCurrentItem(int item);
    void setOffsetFraction(qreal fraction);
    void setScrolling(bool scrolling);

  signals:
    void initialItemChanged();
    void itemCountChanged();
    void currentItemChanged();
    void currentItemOffsetFractionChanged();
    void isScrollInProgressChanged();
    void _countChanged();
    void _currentItemChanged();
    void _jumpRequested(int item, bool animated);

  private:
    void updateCurrentItem(int item);
    static int boundedItem(qreal item, int count);

    int m_initialItem = 0;
    QJSValue m_itemCount{0};
    int m_currentItem = 0;
    qreal m_offsetFraction = 0;
    bool m_scrolling = false;
    bool m_followsInitial = true;
};

} // namespace md3e
