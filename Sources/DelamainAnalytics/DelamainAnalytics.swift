// DelamainAnalytics
// Type-safe analytics for Swift 6.

/// DelamainAnalytics provides a unified, type-safe interface for analytics in iOS/macOS apps.
///
/// ## Overview
///
/// DelamainAnalytics offers:
/// - **Event Tracking** — Type-safe events with properties
/// - **User Identity** — Identify users and set traits
/// - **Multiple Providers** — Firebase, Mixpanel, custom backends
/// - **Batching** — Queue events for efficient delivery
///
/// ## Quick Start
///
/// ```swift
/// import DelamainAnalytics
///
/// let analytics = AnalyticsManager(provider: ConsoleAnalyticsProvider())
///
/// // Track events
/// await analytics.track("button_tapped", properties: ["button_id": "checkout"])
///
/// // Identify user
/// await analytics.identify(userId: "user_123", traits: ["plan": "premium"])
///
/// // Screen tracking
/// await analytics.trackScreen("HomeScreen")
/// ```
///
/// ## Thread Safety
///
/// AnalyticsManager is actor-isolated, making it safe to use from any context.
public enum DelamainAnalytics {
    /// The current version of DelamainAnalytics.
    public static let version = "1.0.0"
}
