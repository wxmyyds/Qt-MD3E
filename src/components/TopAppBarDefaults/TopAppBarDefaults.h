#pragma once

#include "../TopAppBarColors/TopAppBarColors.h"
#include <QRectF>

namespace md3e {

class TopAppBarDefaults : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal topAppBarExpandedHeight READ topAppBarExpandedHeight NOTIFY topAppBarExpandedHeightChanged FINAL)
    Q_PROPERTY(qreal mediumAppBarCollapsedHeight READ mediumAppBarCollapsedHeight NOTIFY mediumAppBarCollapsedHeightChanged FINAL)
    Q_PROPERTY(qreal mediumFlexibleAppBarWithoutSubtitleExpandedHeight READ mediumFlexibleAppBarWithoutSubtitleExpandedHeight NOTIFY mediumFlexibleAppBarWithoutSubtitleExpandedHeightChanged FINAL)
    Q_PROPERTY(qreal mediumFlexibleAppBarWithSubtitleExpandedHeight READ mediumFlexibleAppBarWithSubtitleExpandedHeight NOTIFY mediumFlexibleAppBarWithSubtitleExpandedHeightChanged FINAL)
    Q_PROPERTY(qreal largeAppBarCollapsedHeight READ largeAppBarCollapsedHeight NOTIFY largeAppBarCollapsedHeightChanged FINAL)
    Q_PROPERTY(qreal largeFlexibleAppBarWithoutSubtitleExpandedHeight READ largeFlexibleAppBarWithoutSubtitleExpandedHeight NOTIFY largeFlexibleAppBarWithoutSubtitleExpandedHeightChanged FINAL)
    Q_PROPERTY(qreal largeFlexibleAppBarWithSubtitleExpandedHeight READ largeFlexibleAppBarWithSubtitleExpandedHeight NOTIFY largeFlexibleAppBarWithSubtitleExpandedHeightChanged FINAL)
    Q_PROPERTY(QRectF windowInsets READ windowInsets CONSTANT FINAL)
    Q_PROPERTY(QRectF contentPadding READ contentPadding CONSTANT FINAL)

  public:
    explicit TopAppBarDefaults(QObject *parent = nullptr);
    qreal topAppBarExpandedHeight() const { return m_topAppBarExpandedHeight; }
    qreal mediumAppBarCollapsedHeight() const { return m_mediumAppBarCollapsedHeight; }
    qreal mediumFlexibleAppBarWithoutSubtitleExpandedHeight() const { return m_mediumFlexibleAppBarWithoutSubtitleExpandedHeight; }
    qreal mediumFlexibleAppBarWithSubtitleExpandedHeight() const { return m_mediumFlexibleAppBarWithSubtitleExpandedHeight; }
    qreal largeAppBarCollapsedHeight() const { return m_largeAppBarCollapsedHeight; }
    qreal largeFlexibleAppBarWithoutSubtitleExpandedHeight() const { return m_largeFlexibleAppBarWithoutSubtitleExpandedHeight; }
    qreal largeFlexibleAppBarWithSubtitleExpandedHeight() const { return m_largeFlexibleAppBarWithSubtitleExpandedHeight; }
    QRectF windowInsets() const { return {}; }
    QRectF contentPadding() const { return {}; }
    Q_INVOKABLE TopAppBarColors *topAppBarColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE TopAppBarColors *centerAlignedTopAppBarColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE TopAppBarColors *mediumTopAppBarColors(const QVariantMap &overrides = {}) const;
    Q_INVOKABLE TopAppBarColors *largeTopAppBarColors(const QVariantMap &overrides = {}) const;

  signals:
    void topAppBarExpandedHeightChanged();
    void mediumAppBarCollapsedHeightChanged();
    void mediumFlexibleAppBarWithoutSubtitleExpandedHeightChanged();
    void mediumFlexibleAppBarWithSubtitleExpandedHeightChanged();
    void largeAppBarCollapsedHeightChanged();
    void largeFlexibleAppBarWithoutSubtitleExpandedHeightChanged();
    void largeFlexibleAppBarWithSubtitleExpandedHeightChanged();

  private:
    void refresh();
    qreal m_topAppBarExpandedHeight = 0;
    qreal m_mediumAppBarCollapsedHeight = 0;
    qreal m_mediumFlexibleAppBarWithoutSubtitleExpandedHeight = 0;
    qreal m_mediumFlexibleAppBarWithSubtitleExpandedHeight = 0;
    qreal m_largeAppBarCollapsedHeight = 0;
    qreal m_largeFlexibleAppBarWithoutSubtitleExpandedHeight = 0;
    qreal m_largeFlexibleAppBarWithSubtitleExpandedHeight = 0;
};

} // namespace md3e
