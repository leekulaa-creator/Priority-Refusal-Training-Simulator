## Description

This PR introduces two smart contracts that work together to help users build healthier boundary-setting habits through blockchain-based training.

## Contracts Overview

### Request Anti-Inertia Filter

**Purpose**: Detects automatic "yes" impulses within the first 10 seconds of receiving requests

**Key Features**:
- Request tracking with timestamp and response time monitoring
- Impulse detection flagging (responses under 10 seconds)
- User statistics tracking (impulse count, deliberate responses, acceptance/decline rates)
- Training progress system with levels, points, and achievement streaks
- Read-only functions for retrieving user stats and system-wide metrics

**Main Functions**:
- `record-request` - Creates a new request entry for tracking
- `record-response` - Records user's response and calculates if it was impulsive
- `get-user-stats` - Retrieves individual user performance metrics
- `get-training-progress` - Returns gamification progress (level, points, streaks)

### Gracious Decline Template Kit

**Purpose**: Generates polite, specific, boundary-honoring decline templates

**Key Features**:
- Template library with 6 categories (time constraints, priorities, capacity, scope, personal/professional boundaries)
- Template effectiveness tracking with success/failure metrics
- User preferences for tone and formality levels
- Usage analytics and feedback collection
- Custom template creation alongside default templates

**Main Functions**:
- `create-default-template` - Owner-only function to add system templates
- `create-custom-template` - Users can create personalized decline templates
- `use-template` - Records template usage with context tracking
- `record-feedback` - Captures effectiveness data to improve recommendations
- `set-user-preferences` - Customizes template suggestions based on user preferences

## Technical Implementation

**Data Structures**:
- Maps for efficient request/template storage and retrieval
- User-specific tracking for personalized insights
- Category-based organization for template management

**Clarity Best Practices**:
- All contracts pass `clarinet check` validation
- Proper error handling with custom error codes
- Read-only functions for gas-efficient data retrieval
- Private helper functions for code modularity
- Type-safe data structures with explicit schemas

**Testing & Validation**:
- ✅ Contracts compile without errors
- ✅ Type consistency verified across all functions
- ✅ Data maps properly structured
- ✅ Test files generated for both contracts

## Use Cases

1. **Personal Development**: Track patterns of over-commitment and build pause reflexes
2. **Professional Growth**: Maintain boundaries while preserving relationships
3. **Data-Driven Insights**: Analyze personal response patterns over time
4. **Habit Formation**: Gamification elements encourage consistent boundary practice
5. **Template Library**: Access proven decline strategies for various scenarios

## Benefits

- **Immutable Progress**: Blockchain ensures training history cannot be lost or manipulated
- **Self-Awareness**: Quantifiable metrics reveal unconscious acceptance patterns
- **Skill Building**: Template library provides language for graceful declines
- **Privacy**: All data stored on-chain under user control
- **Transparency**: Open-source contracts enable community verification

## Contract Statistics

- **Request Anti-Inertia Filter**: 300+ lines of Clarity code
- **Gracious Decline Template Kit**: 462+ lines of Clarity code
- **Total Functions**: 25+ public and read-only functions
- **Data Maps**: 9 specialized maps for comprehensive tracking

## Future Enhancements

Potential improvements for subsequent iterations:
- Inter-contract communication for integrated workflows
- Advanced analytics dashboards
- Community template sharing mechanism
- Integration with external notification systems
- Machine learning-powered template recommendations

## Testing Instructions

```bash
# Install dependencies
npm install

# Run Clarinet checks
clarinet check

# Execute test suite
npm test

# Deploy to devnet
clarinet integrate
```

## Related Issues

This implementation addresses the core requirements for building boundary-setting muscle memory through:
- Real-time impulse detection
- Professional decline response generation
- Progress tracking and gamification
- Data-driven self-improvement
