import Testing
import Foundation
@testable import DelamainAnalytics

@Suite("AnalyticsManager Tests")
struct AnalyticsManagerTests {

    @Test("Creates manager with single provider")
    func createsManagerWithSingleProvider() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.track("test")

        let events = provider.trackedEvents
        #expect(events.count == 1)
    }

    @Test("Creates manager with multiple providers")
    func createsManagerWithMultipleProviders() async {
        let mock1 = MockAnalyticsProvider()
        let mock2 = MockAnalyticsProvider()
        let manager = AnalyticsManager(providers: [mock1, mock2])

        await manager.track("test")

        let events1 = mock1.trackedEvents
        let events2 = mock2.trackedEvents

        #expect(events1.count == 1)
        #expect(events2.count == 1)
    }

    @Test("Tracks event by name")
    func tracksEventByName() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.track("button_tap")

        let events = provider.trackedEvents
        #expect(events[0].name == "button_tap")
    }

    @Test("Tracks event with properties")
    func tracksEventWithProperties() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.track("purchase", properties: ["product_id": "123", "price": 9.99])

        let events = provider.trackedEvents
        #expect(events[0].properties["product_id"] == .string("123"))
        #expect(events[0].properties["price"] == .double(9.99))
    }

    @Test("Tracks event object")
    func tracksEventObject() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        let event = AnalyticsEvent(name: "custom_event", properties: ["key": "value"])
        await manager.track(event)

        let events = provider.trackedEvents
        #expect(events[0].name == "custom_event")
        #expect(events[0].properties["key"] == .string("value"))
    }

    @Test("Does not track when disabled")
    func doesNotTrackWhenDisabled() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.setEnabled(false)
        await manager.track("test")

        let events = provider.trackedEvents
        #expect(events.isEmpty)
    }

    @Test("Global properties included in events")
    func globalPropertiesIncludedInEvents() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.setGlobalProperties(["app_version": "1.0.0"])
        await manager.track("test")

        let events = provider.trackedEvents
        #expect(events[0].properties["app_version"] == .string("1.0.0"))
    }

    @Test("Event properties override global properties")
    func eventPropertiesOverrideGlobalProperties() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.setGlobalProperties(["key": "global"])
        await manager.track("test", properties: ["key": "event"])

        let events = provider.trackedEvents
        #expect(events[0].properties["key"] == .string("event"))
    }

    @Test("Add global properties merges with existing")
    func addGlobalPropertiesMerges() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.setGlobalProperties(["a": "1"])
        await manager.addGlobalProperties(["b": "2"])
        await manager.track("test")

        let events = provider.trackedEvents
        #expect(events[0].properties["a"] == .string("1"))
        #expect(events[0].properties["b"] == .string("2"))
    }

    @Test("Remove global property")
    func removeGlobalProperty() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.setGlobalProperties(["a": "1", "b": "2"])
        await manager.removeGlobalProperty("a")
        await manager.track("test")

        let events = provider.trackedEvents
        #expect(events[0].properties["a"] == nil)
        #expect(events[0].properties["b"] == .string("2"))
    }

    @Test("Identifies user")
    func identifiesUser() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.identify(userId: "user123", traits: ["plan": "premium"])

        let users = provider.identifiedUsers
        #expect(users.count == 1)
        #expect(users[0].userId == "user123")
        #expect(users[0].traits["plan"] == .string("premium"))
    }

    @Test("Current user ID after identify")
    func currentUserIdAfterIdentify() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        #expect(await manager.currentUserId == nil)

        await manager.identify(userId: "user123")

        #expect(await manager.currentUserId == "user123")
    }

    @Test("Sets user properties")
    func setsUserProperties() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.setUserProperties(["level": 5, "premium": true])

        let props = provider.userProperties
        #expect(props.count == 1)
        #expect(props[0]["level"] == .int(5))
        #expect(props[0]["premium"] == .bool(true))
    }

    @Test("Reset clears user ID")
    func resetClearsUserId() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.identify(userId: "user123")
        #expect(await manager.currentUserId == "user123")

        await manager.reset()
        #expect(await manager.currentUserId == nil)
    }

    @Test("Reset calls provider reset")
    func resetCallsProviderReset() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.reset()

        let count = provider.resetCount
        #expect(count == 1)
    }

    @Test("Flush calls provider flush")
    func flushCallsProviderFlush() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.flush()

        let count = provider.flushCount
        #expect(count == 1)
    }
}

@Suite("AnalyticsManager Screen Tracking Tests")
struct AnalyticsManagerScreenTests {

    @Test("Tracks screen view")
    func tracksScreenView() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.trackScreen("HomeScreen")

        let events = provider.trackedEvents
        #expect(events[0].name == "screen_view")
        #expect(events[0].properties["screen_name"] == .string("HomeScreen"))
    }

    @Test("Tracks screen view with class")
    func tracksScreenViewWithClass() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.trackScreen("HomeScreen", screenClass: "HomeViewController")

        let events = provider.trackedEvents
        #expect(events[0].properties["screen_class"] == .string("HomeViewController"))
    }

    @Test("Tracks screen view with properties")
    func tracksScreenViewWithProperties() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.trackScreen("ProductScreen", properties: ["product_id": "123"])

        let events = provider.trackedEvents
        #expect(events[0].properties["product_id"] == .string("123"))
    }
}

@Suite("AnalyticsManager Common Events Tests")
struct AnalyticsManagerCommonEventsTests {

    @Test("Tracks app launch")
    func tracksAppLaunch() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.trackAppLaunch()

        let events = provider.trackedEvents
        #expect(events[0].name == "app_launch")
    }

    @Test("Tracks app foreground")
    func tracksAppForeground() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.trackAppForeground()

        let events = provider.trackedEvents
        #expect(events[0].name == "app_foreground")
    }

    @Test("Tracks app background")
    func tracksAppBackground() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.trackAppBackground()

        let events = provider.trackedEvents
        #expect(events[0].name == "app_background")
    }

    @Test("Tracks login")
    func tracksLogin() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.trackLogin(method: "apple")

        let events = provider.trackedEvents
        #expect(events[0].name == "login")
        #expect(events[0].properties["method"] == .string("apple"))
    }

    @Test("Tracks signup")
    func tracksSignup() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.trackSignup(method: "email")

        let events = provider.trackedEvents
        #expect(events[0].name == "sign_up")
        #expect(events[0].properties["method"] == .string("email"))
    }

    @Test("Tracks logout")
    func tracksLogout() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.trackLogout()

        let events = provider.trackedEvents
        #expect(events[0].name == "logout")
    }

    @Test("Tracks purchase")
    func tracksPurchase() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.trackPurchase(productId: "premium_monthly", price: 9.99)

        let events = provider.trackedEvents
        #expect(events[0].name == "purchase")
        #expect(events[0].properties["product_id"] == .string("premium_monthly"))
        #expect(events[0].properties["price"] == .double(9.99))
        #expect(events[0].properties["currency"] == .string("USD"))
        #expect(events[0].properties["quantity"] == .int(1))
        #expect(events[0].properties["value"] == .double(9.99))
    }

    @Test("Tracks purchase with quantity")
    func tracksPurchaseWithQuantity() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.trackPurchase(productId: "item", price: 5.00, quantity: 3)

        let events = provider.trackedEvents
        #expect(events[0].properties["quantity"] == .int(3))
        #expect(events[0].properties["value"] == .double(15.00))
    }

    @Test("Tracks error")
    func tracksError() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        enum TestError: Error {
            case somethingWentWrong
        }

        await manager.trackError(TestError.somethingWentWrong, context: "checkout")

        let events = provider.trackedEvents
        #expect(events[0].name == "error")
        #expect(events[0].properties["context"] == .string("checkout"))
    }

    @Test("Tracks button tap")
    func tracksButtonTap() async {
        let provider = MockAnalyticsProvider()
        let manager = AnalyticsManager(provider: provider)

        await manager.trackButtonTap("checkout_button", screen: "CartScreen")

        let events = provider.trackedEvents
        #expect(events[0].name == "button_tap")
        #expect(events[0].properties["button_id"] == .string("checkout_button"))
        #expect(events[0].properties["screen"] == .string("CartScreen"))
    }
}
