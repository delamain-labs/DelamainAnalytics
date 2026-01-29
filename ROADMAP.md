# DelamainAnalytics Roadmap

## v1.0.0 (Current) ✅

### Core Features - DONE
- [x] AnalyticsEvent with type-safe properties
- [x] AnalyticsValue with all primitive types
- [x] ExpressibleBy conformances for clean syntax
- [x] Codable support for persistence
- [x] AnalyticsManager actor for thread safety
- [x] Global properties enrichment
- [x] User identity tracking
- [x] Swift 6 / Sendable compliance

### Providers - DONE
- [x] AnalyticsProvider protocol
- [x] ConsoleAnalyticsProvider for debugging
- [x] CompositeAnalyticsProvider for multiple backends

### Common Events - DONE
- [x] Screen tracking
- [x] App lifecycle (launch, foreground, background)
- [x] Authentication (login, signup, logout)
- [x] Commerce (purchase)
- [x] Error tracking
- [x] Button taps

## v1.1.0 (Planned)

### Provider Integrations
- [ ] Firebase Analytics provider
- [ ] Mixpanel provider
- [ ] Amplitude provider
- [ ] PostHog provider

### Enhanced Features
- [ ] Event batching with persistence
- [ ] Automatic session tracking
- [ ] Automatic screen tracking (SwiftUI)
- [ ] A/B testing integration
- [ ] Feature flags

### Privacy
- [ ] GDPR compliance helpers
- [ ] Opt-out management
- [ ] Data anonymization

## v1.2.0 (Future)

### Advanced Features
- [ ] Funnel tracking
- [ ] Cohort analysis helpers
- [ ] Revenue tracking
- [ ] User journey mapping

### Developer Experience
- [ ] SwiftUI view modifier for screen tracking
- [ ] Property wrappers for tracked properties
- [ ] Analytics debugging dashboard
- [ ] Event schema validation

## Testing Coverage

Current: 59 tests
- AnalyticsEventTests: Event creation, properties, encoding
- AnalyticsValueTests: All value types, conversions, codable
- ConsoleAnalyticsProviderTests: Creation, tracking, enabling
- CompositeAnalyticsProviderTests: Forwarding, enabling, reset
- AnalyticsManagerTests: Tracking, identity, global properties
- AnalyticsManagerScreenTests: Screen tracking
- AnalyticsManagerCommonEventsTests: All common event helpers

## Breaking Changes Policy

- v1.x: No breaking changes to public API
- Deprecations marked with `@available(*, deprecated)`
- Migration guides provided for major versions
