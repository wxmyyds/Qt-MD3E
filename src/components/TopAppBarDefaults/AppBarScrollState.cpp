#include "AppBarScrollState.h"

namespace md3e {

// The initial values drive the corresponding live fields until first write.
// Resolve them together so declaration order cannot affect restoration.
void AppBarScrollState::setInitialContentOffset(qreal value)
{
    if (m_initialContent == value)
        return;
    m_initialContent = value;
    if (!m_contentSet)
        update(m_limit, m_position, value);
    emit initialContentOffsetChanged();
}

void AppBarScrollState::setContentOffset(qreal value)
{
    m_contentSet = true;
    update(m_limit, m_position, value);
}

void AppBarScrollState::setInitialLimit(qreal value)
{
    if (m_initialLimit == value)
        return;
    m_initialLimit = value;
    if (!m_limitSet)
        update(value, m_positionSet ? m_position : m_initialPosition, m_content);
    emit initialLimitChanged();
}

void AppBarScrollState::setInitialPosition(qreal value)
{
    if (m_initialPosition == value)
        return;
    m_initialPosition = value;
    if (!m_positionSet)
        update(m_limit, value, m_content);
    emit initialPositionChanged();
}

void AppBarScrollState::setLimit(qreal value)
{
    setScroll(value, std::nullopt, std::nullopt);
}

void AppBarScrollState::setScroll(qreal limit, std::optional<qreal> position, std::optional<qreal> content)
{
    // Publish one complete sample. A notify handler can replace or detach the state.
    m_limitSet = true;
    if (position)
        m_positionSet = true;
    if (content)
        m_contentSet = true;
    update(limit, position.value_or(m_positionSet ? m_position : m_initialPosition), content.value_or(m_content));
}

void AppBarScrollState::setPosition(qreal value)
{
    m_positionSet = true;
    update(m_limit, value, m_content);
}

void AppBarScrollState::update(qreal limit, qreal position, qreal content)
{
    const qreal beforeLimit = m_limit, beforePosition = m_position, beforeContent = m_content;
    const qreal beforeFraction = fraction(), beforeOverlap = overlap();
    m_limit = qMin<qreal>(0, limit);
    m_position = qBound<qreal>(m_limit, position, 0);
    m_content = content;
    if (beforeLimit != m_limit)
        emit limitChanged();
    if (beforePosition != m_position)
        emit positionChanged();
    if (beforeContent != m_content)
        emit contentOffsetChanged();
    if (beforeFraction != fraction())
        emit fractionChanged();
    if (beforeOverlap != overlap())
        emit overlapChanged();
}

} // namespace md3e
