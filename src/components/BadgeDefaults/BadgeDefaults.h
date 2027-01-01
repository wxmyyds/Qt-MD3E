#pragma once

#include <QColor>
#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class BadgeDefaults : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(QColor containerColor READ containerColor NOTIFY containerColorChanged FINAL)
    Q_PROPERTY(qreal size READ size NOTIFY sizeChanged FINAL)
    Q_PROPERTY(qreal largeSize READ largeSize NOTIFY largeSizeChanged FINAL)

  public:
    explicit BadgeDefaults(QObject *parent = nullptr);

    QColor containerColor() const { return m_containerColor; }
    qreal size() const { return m_size; }
    qreal largeSize() const { return m_largeSize; }

  signals:
    void containerColorChanged();
    void sizeChanged();
    void largeSizeChanged();

  private:
    void refresh();

    QColor m_containerColor;
    qreal m_size = 0;
    qreal m_largeSize = 0;
};

} // namespace md3e
