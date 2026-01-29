# DelamainAnalytics

Type-safe analytics for Swift 6.

[![Swift 6.0](https://img.shields.io/badge/Swift-6.0-orange.svg)](https://swift.org)
[![Platforms](https://img.shields.io/badge/Platforms-iOS%2017%20|%20macOS%2014%20|%20watchOS%2010%20|%20tvOS%2017%20|%20visionOS%201-blue.svg)](https://developer.apple.com)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

## Features

- **Type-Safe Events** — Strongly typed event properties
- **Multiple Providers** — Firebase, Mixpanel, custom backends
- **User Identity** — Track users and set traits
- **Global Properties** — Automatic enrichment of all events
- **Batching** — Queue events for efficient delivery
- **Swift 6 Ready** — Full Sendable compliance and actor isolation

## Installation

### Swift Package Manager

Add to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/delamain-labs/DelamainAnalytics.git", from: "1.0.0")
]
```

Or in Xcode: File → Add Packages → Enter the repository URL.

## Quick Start

```swift
import DelamainAnalytics

// Create analytics manager
let analytics = AnalyticsManager(provider: ConsoleAnalyticsProvider())

// Track events
await analytics.track("button_tapped", properties: ["button_id": "checkout"])

// Identify user
await analytics.identify(userId: "user_123", traits: ["plan": "premium"])

// Screen tracking
await analytics.trackScreen("HomeScreen")
```

## Event Tracking

### Basic Events

```swift
// Simple event
await analytics.track("app_launch")

// Event with properties
await analytics.track("purchase", properties: [
    "product_id": "premium_monthly",
    "price": 9.99,
    "currency": "USD"
])

// Using AnalyticsEvent
let event = AnalyticsEvent(name: "custom_event", properties: ["key": "value"])
await analytics.track(event)
```

### Type-Safe Properties

Properties are strongly typed with `AnalyticsValue`:

```swift
let properties: [String: AnalyticsValue] = [
    "string": "hello",
    "int": 42,
    "double": 3.14,
    "bool": true,
    "array": ["a", "b", "c"],
    "nested": ["key": "value"]
]
```

## Common Events

Built-in helpers for common analytics patterns:

```swift
// Screen views
await analytics.trackScreen("ProductScreen", screenClass: "ProductViewController")

// Lifecycle
await analytics.trackAppLaunch()
await analytics.trackAppForeground()
await analytics.trackAppBackground()

// Authentication
await analytics.trackLogin(method: "apple")
await analytics.trackSignup(method: "email")
await analytics.trackLogout()

// Commerce
await analytics.trackPurchase(productId: "item_123", price: 9.99, currency: "USD")

// Errors
await analytics.trackError(error, context: "checkout_flow")

// UI interactions
await analytics.trackButtonTap("checkout_button", screen: "CartScreen")
```

## User Identity

```swift
// Identify user with traits
await analytics.identify(userId: "user_123", traits: [
    "email": "user@example.com",
    "plan": "premium",
    "created_at": Date()
])

// Set user properties without identifying
await analytics.setUserProperties(["notification_enabled": true])

// Get current user ID
let userId = await analytics.currentUserId

// Reset on logout
await analytics.reset()
```

## Global Properties

Properties automatically added to all events:

```swift
// Set global properties
await analytics.setGlobalProperties([
    "app_version": "1.0.0",
    "platform": "iOS"
])

// Add/update properties
await analytics.addGlobalProperties(["session_id": sessionId])

// Remove a property
await analytics.removeGlobalProperty("session_id")
```

## Providers

### Console Provider (Debug)

```swift
let analytics = AnalyticsManager(provider: ConsoleAnalyticsProvider())
// Logs: 📊 [10:30:15.123] button_tapped {button_id="checkout"}
```

### Multiple Providers

```swift
let analytics = AnalyticsManager(providers: [
    ConsoleAnalyticsProvider(),
    FirebaseAnalyticsProvider(),
    MixpanelProvider()
])
```

### Custom Provider

```swift
final class MyProvider: AnalyticsProvider {
    let name = "MyBackend"
    var isEnabled = true

    func track(_ event: AnalyticsEvent) async {
        // Send to your backend
        let payload = event.properties.mapValues(\.anyValue)
        await api.trackEvent(name: event.name, properties: payload)
    }

    func identify(userId: String, traits: [String: AnalyticsValue]) async {
        await api.identify(userId: userId, traits: traits.mapValues(\.anyValue))
    }
}
```

## Configuration

```swift
let config = AnalyticsManager.Configuration(
    batchEvents: true,           // Queue events before sending
    batchSize: 20,               // Flush after 20 events
    flushInterval: 30,           // Or after 30 seconds
    trackLifecycleEvents: true   // Auto-track app lifecycle
)

let analytics = AnalyticsManager(
    provider: myProvider,
    configuration: config
)

// Manual flush
await analytics.flush()

// Disable tracking (e.g., for opt-out)
await analytics.setEnabled(false)
```

## Thread Safety

Built for Swift 6 concurrency:

```swift
// AnalyticsManager is an actor - safe from any context
await withTaskGroup(of: Void.self) { group in
    group.addTask { await analytics.track("event_1") }
    group.addTask { await analytics.track("event_2") }
    group.addTask { await analytics.trackScreen("Screen") }
}

// AnalyticsEvent and AnalyticsValue are Sendable
let event = AnalyticsEvent(name: "test")
Task.detached {
    print(event.name)
}
```

## Requirements

- Swift 6.0+
- iOS 17.0+ / macOS 14.0+ / watchOS 10.0+ / tvOS 17.0+ / visionOS 1.0+

## License

MIT License. See [LICENSE](LICENSE) for details.

## Part of Delamain Labs

This package is part of the Delamain Swift ecosystem:

- [DelamainCore](https://github.com/delamain-labs/DelamainCore) - Core utilities
- [DelamainNetworking](https://github.com/delamain-labs/DelamainNetworking) - Async networking
- [DelamainLogger](https://github.com/delamain-labs/DelamainLogger) - Logging framework
- [DelamainStorage](https://github.com/delamain-labs/DelamainStorage) - Local data persistence
- [DelamainAuth](https://github.com/delamain-labs/DelamainAuth) - Authentication
- **DelamainAnalytics** - Analytics ← You are here
