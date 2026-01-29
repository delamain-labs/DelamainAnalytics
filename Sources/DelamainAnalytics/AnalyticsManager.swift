import Foundation

// MARK: - Analytics Manager

/// Central manager for analytics tracking.
///
/// Example:
/// ```swift
/// let analytics = AnalyticsManager(providers: [
///     ConsoleAnalyticsProvider(),
///     FirebaseProvider()
/// ])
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
public actor AnalyticsManager {

    // MARK: - Properties

    private let provider: any AnalyticsProvider
    private var userId: String?
    private var globalProperties: [String: AnalyticsValue] = [:]
    private var isEnabled: Bool = true
    private var eventQueue: [AnalyticsEvent] = []
    private var isProcessingQueue: Bool = false

    /// Configuration for the analytics manager.
    public struct Configuration: Sendable {
        /// Whether to batch events before sending.
        public let batchEvents: Bool

        /// Maximum events to batch before flushing.
        public let batchSize: Int

        /// Maximum time to wait before flushing batch.
        public let flushInterval: TimeInterval

        /// Whether to track app lifecycle events automatically.
        public let trackLifecycleEvents: Bool

        /// Default configuration.
        public static let `default` = Configuration(
            batchEvents: false,
            batchSize: 20,
            flushInterval: 30,
            trackLifecycleEvents: true
        )

        /// Creates a configuration.
        public init(
            batchEvents: Bool = false,
            batchSize: Int = 20,
            flushInterval: TimeInterval = 30,
            trackLifecycleEvents: Bool = true
        ) {
            self.batchEvents = batchEvents
            self.batchSize = batchSize
            self.flushInterval = flushInterval
            self.trackLifecycleEvents = trackLifecycleEvents
        }
    }

    private let configuration: Configuration

    // MARK: - Initialization

    /// Creates an analytics manager with a single provider.
    ///
    /// - Parameters:
    ///   - provider: The analytics provider.
    ///   - configuration: Optional configuration.
    public init(
        provider: any AnalyticsProvider,
        configuration: Configuration = .default
    ) {
        self.provider = provider
        self.configuration = configuration
    }

    /// Creates an analytics manager with multiple providers.
    ///
    /// - Parameters:
    ///   - providers: The analytics providers.
    ///   - configuration: Optional configuration.
    public init(
        providers: [any AnalyticsProvider],
        configuration: Configuration = .default
    ) {
        self.provider = CompositeAnalyticsProvider(providers: providers)
        self.configuration = configuration
    }

    // MARK: - Configuration

    /// Enables or disables analytics tracking.
    public func setEnabled(_ enabled: Bool) {
        self.isEnabled = enabled
    }

    /// Sets global properties included with every event.
    ///
    /// - Parameter properties: The properties to set.
    public func setGlobalProperties(_ properties: [String: AnalyticsValue]) {
        self.globalProperties = properties
    }

    /// Adds or updates global properties.
    ///
    /// - Parameter properties: The properties to add/update.
    public func addGlobalProperties(_ properties: [String: AnalyticsValue]) {
        for (key, value) in properties {
            globalProperties[key] = value
        }
    }

    /// Removes a global property.
    ///
    /// - Parameter key: The property key to remove.
    public func removeGlobalProperty(_ key: String) {
        globalProperties.removeValue(forKey: key)
    }

    // MARK: - Tracking

    /// Tracks an analytics event.
    ///
    /// - Parameter event: The event to track.
    public func track(_ event: AnalyticsEvent) async {
        guard isEnabled else { return }

        // Merge global properties (event properties take precedence)
        var mergedProperties = globalProperties
        for (key, value) in event.properties {
            mergedProperties[key] = value
        }

        let enrichedEvent = AnalyticsEvent(
            name: event.name,
            properties: mergedProperties,
            timestamp: event.timestamp
        )

        if configuration.batchEvents {
            eventQueue.append(enrichedEvent)
            if eventQueue.count >= configuration.batchSize {
                await flushQueue()
            }
        } else {
            await provider.track(enrichedEvent)
        }
    }

    /// Tracks an event by name with optional properties.
    ///
    /// - Parameters:
    ///   - name: The event name.
    ///   - properties: Optional event properties.
    public func track(_ name: String, properties: [String: AnalyticsValue] = [:]) async {
        let event = AnalyticsEvent(name: name, properties: properties)
        await track(event)
    }

    /// Tracks a screen view.
    ///
    /// - Parameters:
    ///   - screenName: The screen name.
    ///   - screenClass: Optional screen class name.
    ///   - properties: Additional properties.
    public func trackScreen(
        _ screenName: String,
        screenClass: String? = nil,
        properties: [String: AnalyticsValue] = [:]
    ) async {
        var props = properties
        props["screen_name"] = .string(screenName)
        if let screenClass {
            props["screen_class"] = .string(screenClass)
        }

        await track("screen_view", properties: props)
    }

    // MARK: - User Identity

    /// Identifies the current user.
    ///
    /// - Parameters:
    ///   - userId: The user's unique identifier.
    ///   - traits: Optional user traits/properties.
    public func identify(userId: String, traits: [String: AnalyticsValue] = [:]) async {
        guard isEnabled else { return }

        self.userId = userId
        await provider.identify(userId: userId, traits: traits)
    }

    /// Sets user properties without identifying.
    ///
    /// - Parameter properties: The properties to set.
    public func setUserProperties(_ properties: [String: AnalyticsValue]) async {
        guard isEnabled else { return }
        await provider.setUserProperties(properties)
    }

    /// Resets the user identity (call on logout).
    public func reset() async {
        userId = nil
        globalProperties.removeAll()
        await provider.reset()
    }

    /// The current user ID, if identified.
    public var currentUserId: String? {
        userId
    }

    // MARK: - Queue Management

    /// Flushes any queued events immediately.
    public func flush() async {
        await flushQueue()
        await provider.flush()
    }

    private func flushQueue() async {
        guard !eventQueue.isEmpty, !isProcessingQueue else { return }

        isProcessingQueue = true
        let eventsToFlush = eventQueue
        eventQueue.removeAll()

        for event in eventsToFlush {
            await provider.track(event)
        }

        isProcessingQueue = false
    }
}

// MARK: - Common Events

extension AnalyticsManager {
    /// Tracks an app launch event.
    public func trackAppLaunch() async {
        await track("app_launch")
    }

    /// Tracks an app foreground event.
    public func trackAppForeground() async {
        await track("app_foreground")
    }

    /// Tracks an app background event.
    public func trackAppBackground() async {
        await track("app_background")
    }

    /// Tracks a login event.
    ///
    /// - Parameter method: The login method (e.g., "email", "apple", "google").
    public func trackLogin(method: String) async {
        await track("login", properties: ["method": .string(method)])
    }

    /// Tracks a signup event.
    ///
    /// - Parameter method: The signup method.
    public func trackSignup(method: String) async {
        await track("sign_up", properties: ["method": .string(method)])
    }

    /// Tracks a logout event.
    public func trackLogout() async {
        await track("logout")
    }

    /// Tracks a purchase event.
    ///
    /// - Parameters:
    ///   - productId: The product identifier.
    ///   - price: The purchase price.
    ///   - currency: The currency code (e.g., "USD").
    ///   - quantity: The quantity purchased.
    public func trackPurchase(
        productId: String,
        price: Double,
        currency: String = "USD",
        quantity: Int = 1
    ) async {
        await track("purchase", properties: [
            "product_id": .string(productId),
            "price": .double(price),
            "currency": .string(currency),
            "quantity": .int(quantity),
            "value": .double(price * Double(quantity))
        ])
    }

    /// Tracks an error event.
    ///
    /// - Parameters:
    ///   - error: The error that occurred.
    ///   - context: Optional context about where the error occurred.
    public func trackError(_ error: Error, context: String? = nil) async {
        var props: [String: AnalyticsValue] = [
            "error_type": .string(String(describing: type(of: error))),
            "error_message": .string(error.localizedDescription)
        ]
        if let context {
            props["context"] = .string(context)
        }
        await track("error", properties: props)
    }

    /// Tracks a button tap event.
    ///
    /// - Parameters:
    ///   - buttonId: The button identifier.
    ///   - screen: The screen where the button was tapped.
    public func trackButtonTap(_ buttonId: String, screen: String? = nil) async {
        var props: [String: AnalyticsValue] = ["button_id": .string(buttonId)]
        if let screen {
            props["screen"] = .string(screen)
        }
        await track("button_tap", properties: props)
    }
}
