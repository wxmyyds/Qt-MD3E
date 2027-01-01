#pragma once

#include "../SearchTopAppBarColors/SearchTopAppBarColors.h"
#include <QRectF>

namespace md3e {

class SearchBarDefaults : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(qreal inputFieldHeight READ inputFieldHeight NOTIFY inputFieldHeightChanged FINAL)
    Q_PROPERTY(qreal inputFieldShape READ inputFieldShape NOTIFY inputFieldShapeChanged FINAL)
    Q_PROPERTY(qreal dockedShape READ dockedShape NOTIFY dockedShapeChanged FINAL)
    Q_PROPERTY(qreal fullScreenShape READ fullScreenShape CONSTANT FINAL)
    Q_PROPERTY(qreal tonalElevation READ tonalElevation CONSTANT FINAL)
    Q_PROPERTY(qreal shadowElevation READ shadowElevation CONSTANT FINAL)
    Q_PROPERTY(QRectF windowInsets READ windowInsets CONSTANT FINAL)

  public:
    explicit SearchBarDefaults(QObject *parent = nullptr);
    qreal inputFieldHeight() const { return m_height; }
    qreal inputFieldShape() const { return m_height / 2; }
    qreal dockedShape() const { return m_docked; }
    qreal fullScreenShape() const { return 0; }
    qreal tonalElevation() const { return 0; }
    qreal shadowElevation() const { return 0; }
    QRectF windowInsets() const { return {}; }
    Q_INVOKABLE static SearchBarColors *colors(const QVariantMap &overrides = {});
    Q_INVOKABLE static SearchBarColors *containedColors(const QVariantMap &overrides = {});
    Q_INVOKABLE static SearchTopAppBarColors *searchTopAppBarColors(const QVariantMap &overrides = {});
    Q_INVOKABLE static TextFieldColors *inputFieldColors(const QVariantMap &overrides = {});

  signals:
    void inputFieldHeightChanged();
    void inputFieldShapeChanged();
    void dockedShapeChanged();

  private:
    qreal m_height = 0, m_docked = 0;
};

} // namespace md3e
