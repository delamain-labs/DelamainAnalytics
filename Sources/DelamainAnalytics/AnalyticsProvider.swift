import Foundation

// MARK: - Analytics Provider Protocol

/// Protocol for analytics backend providers.
///
/// Implement this protocol to integrate with analytics services like Firebase,
/// Mixpanel, Amplitude, or custom backends.
///
/// Example:
/// ```swift
/// final class FirebaseProvider: AnalyticsProvider {
///     let name = "Firebase"
///
///     func track(_ event: AnalyticsEvent) async {
///         Analytics.logEvent(event.name, parameters: event.properties.mapValues(\.anyValue))
///     }
///
///     func identify(userId: String, traits: [String: AnalyticsValue]) async {
///         Analytics.setUserID(userId)
///         for (key, value) in traits {
///             Analytics.setUserProperty(String(describing: value), forName: key)
///         }
///     }
/// }
/// ```
public protocol AnalyticsProvider: Sendable {
    /// The provider's name (for logging/debugging).
    var name: String { get }

    /// Whether the provider is enabled.
    var isEnabled: Bool { get }

    /// Tracks an analytics event.
    ///
    /// - Parameter event: The event to track.
    func track(_ event: AnalyticsEvent) async

    /// Identifies the current user.
    ///
    /// - Parameters:
    ///   - userId: The user's unique identifier.
    ///   - traits: Optional user traits/properties.
    func identify(userId: String, traits: [String: AnalyticsValue]) async

    /// Sets user properties without identifying.
    ///
    /// - Parameter properties: The properties to set.
    func setUserProperties(_ properties: [String: AnalyticsValue]) async

    /// Resets the user identity (e.g., on logout).
    func reset() async

    /// Flushes any queued events immediately.
    func flush() async
}

// MARK: - Default Implementations

extension AnalyticsProvider {
    public var isEnabled: Bool { true }

    public func identify(userId: String, traits: [String: AnalyticsValue]) async {
        // Default: no-op
    }

    public func setUserProperties(_ properties: [String: AnalyticsValue]) async {
        // Default: no-op
    }

    public func reset() async {
        // Default: no-op
    }

    public func flush() async {
        // Default: no-op
    }
}

// MARK: - Console Provider

/// A provider that logs events to the console (for debugging).
public final class ConsoleAnalyticsProvider: AnalyticsProvider, @unchecked Sendable {
    public let name = "Console"
    public var isEnabled: Bool

    private let dateFormatter: DateFormatter

    /// Creates a console provider.
    ///
    /// - Parameter enabled: Whether logging is enabled (default: true in DEBUG).
    public init(enabled: Bool? = nil) {
        #if DEBUG
        self.isEnabled = enabled ?? true
        #else
        self.isEnabled = enabled ?? false
        #endif

        self.dateFormatter = DateFormatter()
        self.dateFormatter.dateFormat = "HH:mm:ss.SSS"
    }

    public func track(_ event: AnalyticsEvent) async {
        guard isEnabled else { return }

        let time = dateFormatter.string(from: event.timestamp)
        var output = "📊 [\(time)] \(event.name)"

        if !event.properties.isEmpty {
            let props = event.properties.map { "\($0.key)=\($0.value)" }.joined(separator: ", ")
            output += " {\(props)}"
        }

        print(output)
    }

    public func identify(userId: String, traits: [String: AnalyticsValue]) async {
        guard isEnabled else { return }
        print("📊 Identify: \(userId)")
        if !traits.isEmpty {
            let traitStr = traits.map { "\($0.key)=\($0.value)" }.joined(separator: ", ")
            print("   Traits: \(traitStr)")
        }
    }

    public func setUserProperties(_ properties: [String: AnalyticsValue]) async {
        guard isEnabled else { return }
        let props = properties.map { "\($0.key)=\($0.value)" }.joined(separator: ", ")
        print("📊 Set User Properties: \(props)")
    }

    public func reset() async {
        guard isEnabled else { return }
        print("📊 Reset user identity")
    }
}

// MARK: - Composite Provider

/// A provider that forwards events to multiple providers.
public final class CompositeAnalyticsProvider: AnalyticsProvider, @unchecked Sendable {
    public let name = "Composite"
    public var isEnabled: Bool = true

    private let providers: [any AnalyticsProvider]

    /// Creates a composite provider.
    ///
    /// - Parameter providers: The providers to forward events to.
    public init(providers: [any AnalyticsProvider]) {
        self.providers = providers
    }

    public func track(_ event: AnalyticsEvent) async {
        guard isEnabled else { return }
        await withTaskGroup(of: Void.self) { group in
            for provider in providers where provider.isEnabled {
                group.addTask {
                    await provider.track(event)
                }
            }
        }
    }

    public func identify(userId: String, traits: [String: AnalyticsValue]) async {
        guard isEnabled else { return }
        await withTaskGroup(of: Void.self) { group in
            for provider in providers where provider.isEnabled {
                group.addTask {
                    await provider.identify(userId: userId, traits: traits)
                }
            }
        }
    }

    public func setUserProperties(_ properties: [String: AnalyticsValue]) async {
        guard isEnabled else { return }
        await withTaskGroup(of: Void.self) { group in
            for provider in providers where provider.isEnabled {
                group.addTask {
                    await provider.setUserProperties(properties)
                }
            }
        }
    }

    public func reset() async {
        guard isEnabled else { return }
        await withTaskGroup(of: Void.self) { group in
            for provider in providers where provider.isEnabled {
                group.addTask {
                    await provider.reset()
                }
            }
        }
    }

    public func flush() async {
        guard isEnabled else { return }
        await withTaskGroup(of: Void.self) { group in
            for provider in providers where provider.isEnabled {
                group.addTask {
                    await provider.flush()
                }
            }
        }
    }
}
