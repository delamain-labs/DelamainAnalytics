import Testing
import Foundation
@testable import DelamainAnalytics

@Suite("AnalyticsEvent Tests")
struct AnalyticsEventTests {

    @Test("Creates event with name only")
    func createsEventWithNameOnly() {
        let event = AnalyticsEvent(name: "test_event")

        #expect(event.name == "test_event")
        #expect(event.properties.isEmpty)
    }

    @Test("Creates event with properties")
    func createsEventWithProperties() {
        let event = AnalyticsEvent(
            name: "purchase",
            properties: ["product_id": "123", "price": 9.99]
        )

        #expect(event.name == "purchase")
        #expect(event.properties["product_id"] == .string("123"))
        #expect(event.properties["price"] == .double(9.99))
    }

    @Test("Creates event with custom timestamp")
    func createsEventWithCustomTimestamp() {
        let timestamp = Date(timeIntervalSince1970: 1000)
        let event = AnalyticsEvent(name: "test", timestamp: timestamp)

        #expect(event.timestamp == timestamp)
    }

    @Test("Event has unique ID")
    func eventHasUniqueID() {
        let event1 = AnalyticsEvent(name: "test")
        let event2 = AnalyticsEvent(name: "test")

        #expect(event1.id != event2.id)
    }

    @Test("Creates event from Any dictionary")
    func createsEventFromAnyDictionary() {
        let event = AnalyticsEvent(
            name: "test",
            properties: ["string": "hello", "int": 42, "bool": true] as [String: Any]
        )

        #expect(event.properties["string"] == .string("hello"))
        #expect(event.properties["int"] == .int(42))
        #expect(event.properties["bool"] == .bool(true))
    }

    @Test("Event is Sendable")
    func eventIsSendable() async {
        let event = AnalyticsEvent(name: "test", properties: ["key": "value"])

        await withTaskGroup(of: String.self) { group in
            group.addTask {
                return event.name
            }
            for await name in group {
                #expect(name == "test")
            }
        }
    }

    @Test("Event is Codable")
    func eventIsCodable() throws {
        let event = AnalyticsEvent(
            name: "test",
            properties: ["key": "value", "count": 42]
        )

        let encoder = JSONEncoder()
        let data = try encoder.encode(event)

        let decoder = JSONDecoder()
        let decoded = try decoder.decode(AnalyticsEvent.self, from: data)

        #expect(decoded.name == event.name)
        #expect(decoded.properties == event.properties)
    }
}

@Suite("AnalyticsValue Tests")
struct AnalyticsValueTests {

    @Test("Creates string value")
    func createsStringValue() {
        let value: AnalyticsValue = "hello"
        #expect(value == .string("hello"))
    }

    @Test("Creates int value")
    func createsIntValue() {
        let value: AnalyticsValue = 42
        #expect(value == .int(42))
    }

    @Test("Creates double value")
    func createsDoubleValue() {
        let value: AnalyticsValue = 3.14
        #expect(value == .double(3.14))
    }

    @Test("Creates bool value")
    func createsBoolValue() {
        let value: AnalyticsValue = true
        #expect(value == .bool(true))
    }

    @Test("Creates array value")
    func createsArrayValue() {
        let value: AnalyticsValue = ["a", "b", "c"]
        #expect(value == .array([.string("a"), .string("b"), .string("c")]))
    }

    @Test("Creates dictionary value")
    func createsDictionaryValue() {
        let value: AnalyticsValue = ["key": "value"]
        #expect(value == .dictionary(["key": .string("value")]))
    }

    @Test("Creates null value")
    func createsNullValue() {
        let value: AnalyticsValue = nil
        #expect(value == .null)
    }

    @Test("Creates value from Any")
    func createsValueFromAny() {
        #expect(AnalyticsValue(any: "test") == .string("test"))
        #expect(AnalyticsValue(any: 123) == .int(123))
        #expect(AnalyticsValue(any: 1.5) == .double(1.5))
        #expect(AnalyticsValue(any: true) == .bool(true))
    }

    @Test("Returns nil for unsupported Any type")
    func returnsNilForUnsupportedType() {
        struct CustomType {}
        #expect(AnalyticsValue(any: CustomType()) == nil)
    }

    @Test("AnyValue returns underlying value")
    func anyValueReturnsUnderlyingValue() {
        let stringValue = AnalyticsValue.string("test")
        #expect(stringValue.anyValue as? String == "test")

        let intValue = AnalyticsValue.int(42)
        #expect(intValue.anyValue as? Int == 42)
    }

    @Test("Description formats correctly")
    func descriptionFormatsCorrectly() {
        #expect(AnalyticsValue.string("test").description == "\"test\"")
        #expect(AnalyticsValue.int(42).description == "42")
        #expect(AnalyticsValue.bool(true).description == "true")
        #expect(AnalyticsValue.null.description == "null")
    }

    @Test("Value is Codable")
    func valueIsCodable() throws {
        let values: [AnalyticsValue] = [
            .string("test"),
            .int(42),
            .double(3.14),
            .bool(true),
            .null,
            .array([.string("a"), .int(1)]),
            .dictionary(["key": .string("value")])
        ]

        let encoder = JSONEncoder()
        let decoder = JSONDecoder()

        for value in values {
            let data = try encoder.encode(value)
            let decoded = try decoder.decode(AnalyticsValue.self, from: data)
            #expect(decoded == value)
        }
    }
}
