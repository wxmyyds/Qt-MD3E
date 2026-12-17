#pragma once

#include <QVariantMap>

#include "ColorEngine.h"

namespace md3e {

// Optional native Material Color Utilities engine. Implements ColorEngine on
// top of the bundled material-color-utilities C++ library and the Cirrus
// spec-2021/2025 port (third-party/material-color-utilities/).
class McuColorEngine : public ColorEngine {
    Q_OBJECT

  public:
    explicit McuColorEngine(QObject *parent = nullptr);
    ~McuColorEngine() override;

    QVariantMap generateRoles(const QColor &seed, const QString &scheme, bool dark, int spec,
                              double contrast) const override;

    // Extracts a seed from an image file (decode -> Celebi quantize -> official
    // MCU Score). Returns an invalid QColor on failure.
    Q_INVOKABLE QColor seedFromImage(const QString &path) const;
    Q_INVOKABLE QColor seedFromColorString(const QString &hex, bool *ok = nullptr) const;
};

} // namespace md3e
