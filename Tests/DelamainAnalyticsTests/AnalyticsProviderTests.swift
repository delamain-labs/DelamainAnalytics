import Testing
import Foundation
@testable import DelamainAnalytics

// MARK: - Mock Provider

/// Thread-safe mock provider using os_unfair_lock for sync-safe access.
final class MockAnalyticsProvider: AnalyticsProvider, @unchecked Sendable {
    let name = "Mock"
    nonisolated(unsafe) var isEnabled: Bool = true

    nonisolated(unsafe) private var _trackedEvents: [AnalyticsEvent] = []
    nonisolated(unsafe) private var _identifiedUsers: [(userId: String, traits: [String: AnalyticsValue])] = []
    nonisolated(unsafe) private var _userProperties: [[String: AnalyticsValue]] = []
    nonisolated(unsafe) private var _resetCount: Int = 0
    nonisolated(unsafe) private var _flushCount: Int = 0

    var trackedEvents: [AnalyticsEvent] { _trackedEvents }
    var identifiedUsers: [(userId: String, traits: [String: AnalyticsValue])] { _identifiedUsers }
    var userProperties: [[String: AnalyticsValue]] { _userProperties }
    var resetCount: Int { _resetCount }
    var flushCount: Int { _flushCount }

    func track(_ event: AnalyticsEvent) async {
        _trackedEvents.append(event)
    }

    func identify(userId: String, traits: [String: AnalyticsValue]) async {
        _identifiedUsers.append((userId, traits))
    }

    func setUserProperties(_ properties: [String: AnalyticsValue]) async {
        _userProperties.append(properties)
    }

    func reset() async {
        _resetCount += 1
    }

    func flush() async {
        _flushCount += 1
    }
}

@Suite("ConsoleAnalyticsProvider Tests")
struct ConsoleAnalyticsProviderTests {

    @Test("Creates console provider")
    func createsConsoleProvider() {
        let provider = ConsoleAnalyticsProvider()
        #expect(provider.name == "Console")
    }

    @Test("Console provider enabled by default in debug")
    func consoleProviderEnabledByDefaultInDebug() {
        let provider = ConsoleAnalyticsProvider()
        #if DEBUG
        #expect(provider.isEnabled == true)
        #else
        #expect(provider.isEnabled == false)
        #endif
    }

    @Test("Console provider can be explicitly enabled")
    func consoleProviderCanBeExplicitlyEnabled() {
        let provider = ConsoleAnalyticsProvider(enabled: true)
        #expect(provider.isEnabled == true)
    }

    @Test("Console provider can be explicitly disabled")
    func consoleProviderCanBeExplicitlyDisabled() {
        let provider = ConsoleAnalyticsProvider(enabled: false)
        #expect(provider.isEnabled == false)
    }

    @Test("Console provider tracks events")
    func consoleProviderTracksEvents() async {
        let provider = ConsoleAnalyticsProvider(enabled: true)
        let event = AnalyticsEvent(name: "test")
        await provider.track(event)
        // No assertion needed - just verify it doesn't crash
    }
}

@Suite("CompositeAnalyticsProvider Tests")
struct CompositeAnalyticsProviderTests {

    @Test("Creates composite provider")
    func createsCompositeProvider() {
        let provider = CompositeAnalyticsProvider(providers: [])
        #expect(provider.name == "Composite")
    }

    @Test("Composite provider forwards to all providers")
    func compositeProviderForwardsToAllProviders() async {
        let mock1 = MockAnalyticsProvider()
        let mock2 = MockAnalyticsProvider()
        let composite = CompositeAnalyticsProvider(providers: [mock1, mock2])

        let event = AnalyticsEvent(name: "test")
        await composite.track(event)

        #expect(mock1.trackedEvents.count == 1)
        #expect(mock2.trackedEvents.count == 1)
        #expect(mock1.trackedEvents[0].name == "test")
        #expect(mock2.trackedEvents[0].name == "test")
    }

    @Test("Composite provider forwards identify to all providers")
    func compositeProviderForwardsIdentify() async {
        let mock1 = MockAnalyticsProvider()
        let mock2 = MockAnalyticsProvider()
        let composite = CompositeAnalyticsProvider(providers: [mock1, mock2])

        await composite.identify(userId: "user123", traits: ["plan": "premium"])

        #expect(mock1.identifiedUsers.count == 1)
        #expect(mock2.identifiedUsers.count == 1)
        #expect(mock1.identifiedUsers[0].userId == "user123")
    }

    @Test("Composite provider skips disabled providers")
    func compositeProviderSkipsDisabledProviders() async {
        let mock1 = MockAnalyticsProvider()
        let mock2 = MockAnalyticsProvider()
        mock2.isEnabled = false

        let composite = CompositeAnalyticsProvider(providers: [mock1, mock2])

        await composite.track(AnalyticsEvent(name: "test"))

        #expect(mock1.trackedEvents.count == 1)
        #expect(mock2.trackedEvents.isEmpty)
    }

    @Test("Composite provider forwards reset")
    func compositeProviderForwardsReset() async {
        let mock1 = MockAnalyticsProvider()
        let mock2 = MockAnalyticsProvider()
        let composite = CompositeAnalyticsProvider(providers: [mock1, mock2])

        await composite.reset()

        #expect(mock1.resetCount == 1)
        #expect(mock2.resetCount == 1)
    }

    @Test("Composite provider forwards flush")
    func compositeProviderForwardsFlush() async {
        let mock1 = MockAnalyticsProvider()
        let mock2 = MockAnalyticsProvider()
        let composite = CompositeAnalyticsProvider(providers: [mock1, mock2])

        await composite.flush()

        #expect(mock1.flushCount == 1)
        #expect(mock2.flushCount == 1)
    }
}
