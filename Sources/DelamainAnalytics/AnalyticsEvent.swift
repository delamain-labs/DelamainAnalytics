import Foundation

// MARK: - Analytics Event

/// A type-safe analytics event.
///
/// Example:
/// ```swift
/// let event = AnalyticsEvent(
///     name: "button_tapped",
///     properties: ["button_id": "checkout", "screen": "cart"]
/// )
/// ```
public struct AnalyticsEvent: Sendable, Equatable {
    /// The event name (e.g., "purchase_completed", "screen_viewed").
    public let name: String

    /// Event properties as key-value pairs.
    public let properties: [String: AnalyticsValue]

    /// When the event occurred.
    public let timestamp: Date

    /// Unique identifier for this event instance.
    public let id: UUID

    /// Creates an analytics event.
    ///
    /// - Parameters:
    ///   - name: The event name.
    ///   - properties: Optional event properties.
    ///   - timestamp: When the event occurred (defaults to now).
    public init(
        name: String,
        properties: [String: AnalyticsValue] = [:],
        timestamp: Date = Date()
    ) {
        self.name = name
        self.properties = properties
        self.timestamp = timestamp
        self.id = UUID()
    }

    /// Creates an event from a string-keyed dictionary with automatic value conversion.
    ///
    /// - Parameters:
    ///   - name: The event name.
    ///   - properties: Properties that will be converted to AnalyticsValue.
    ///   - timestamp: When the event occurred.
    public init(
        name: String,
        properties: [String: Any],
        timestamp: Date = Date()
    ) {
        self.name = name
        self.properties = properties.compactMapValues { AnalyticsValue(any: $0) }
        self.timestamp = timestamp
        self.id = UUID()
    }
}

// MARK: - Analytics Value

/// A type-safe value for analytics properties.
public enum AnalyticsValue: Sendable, Equatable, CustomStringConvertible {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)
    case date(Date)
    case array([AnalyticsValue])
    case dictionary([String: AnalyticsValue])
    case null

    /// Creates a value from any supported type.
    public init?(any value: Any) {
        switch value {
        case let string as String:
            self = .string(string)
        case let int as Int:
            self = .int(int)
        case let double as Double:
            self = .double(double)
        case let bool as Bool:
            self = .bool(bool)
        case let date as Date:
            self = .date(date)
        case let array as [Any]:
            let converted = array.compactMap { AnalyticsValue(any: $0) }
            self = .array(converted)
        case let dict as [String: Any]:
            let converted = dict.compactMapValues { AnalyticsValue(any: $0) }
            self = .dictionary(converted)
        case is NSNull:
            self = .null
        case nil as Any?:
            self = .null
        default:
            return nil
        }
    }

    /// The underlying value as Any for provider compatibility.
    public var anyValue: Any {
        switch self {
        case .string(let value): return value
        case .int(let value): return value
        case .double(let value): return value
        case .bool(let value): return value
        case .date(let value): return value
        case .array(let values): return values.map(\.anyValue)
        case .dictionary(let dict): return dict.mapValues(\.anyValue)
        case .null: return NSNull()
        }
    }

    public var description: String {
        switch self {
        case .string(let value): return "\"\(value)\""
        case .int(let value): return "\(value)"
        case .double(let value): return "\(value)"
        case .bool(let value): return "\(value)"
        case .date(let value): return value.description
        case .array(let values): return "[\(values.map(\.description).joined(separator: ", "))]"
        case .dictionary(let dict):
            let pairs = dict.map { "\"\($0.key)\": \($0.value.description)" }
            return "{\(pairs.joined(separator: ", "))}"
        case .null: return "null"
        }
    }
}

// MARK: - ExpressibleBy Conformances

extension AnalyticsValue: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) {
        self = .string(value)
    }
}

extension AnalyticsValue: ExpressibleByIntegerLiteral {
    public init(integerLiteral value: Int) {
        self = .int(value)
    }
}

extension AnalyticsValue: ExpressibleByFloatLiteral {
    public init(floatLiteral value: Double) {
        self = .double(value)
    }
}

extension AnalyticsValue: ExpressibleByBooleanLiteral {
    public init(booleanLiteral value: Bool) {
        self = .bool(value)
    }
}

extension AnalyticsValue: ExpressibleByArrayLiteral {
    public init(arrayLiteral elements: AnalyticsValue...) {
        self = .array(elements)
    }
}

extension AnalyticsValue: ExpressibleByDictionaryLiteral {
    public init(dictionaryLiteral elements: (String, AnalyticsValue)...) {
        self = .dictionary(Dictionary(uniqueKeysWithValues: elements))
    }
}

extension AnalyticsValue: ExpressibleByNilLiteral {
    public init(nilLiteral: ()) {
        self = .null
    }
}

// MARK: - Codable

extension AnalyticsValue: Codable {
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()

        if container.decodeNil() {
            self = .null
        } else if let bool = try? container.decode(Bool.self) {
            self = .bool(bool)
        } else if let int = try? container.decode(Int.self) {
            self = .int(int)
        } else if let double = try? container.decode(Double.self) {
            self = .double(double)
        } else if let string = try? container.decode(String.self) {
            self = .string(string)
        } else if let date = try? container.decode(Date.self) {
            self = .date(date)
        } else if let array = try? container.decode([AnalyticsValue].self) {
            self = .array(array)
        } else if let dict = try? container.decode([String: AnalyticsValue].self) {
            self = .dictionary(dict)
        } else {
            throw DecodingError.typeMismatch(
                AnalyticsValue.self,
                DecodingError.Context(
                    codingPath: decoder.codingPath,
                    debugDescription: "Unsupported AnalyticsValue type"
                )
            )
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()

        switch self {
        case .string(let value):
            try container.encode(value)
        case .int(let value):
            try container.encode(value)
        case .double(let value):
            try container.encode(value)
        case .bool(let value):
            try container.encode(value)
        case .date(let value):
            try container.encode(value)
        case .array(let values):
            try container.encode(values)
        case .dictionary(let dict):
            try container.encode(dict)
        case .null:
            try container.encodeNil()
        }
    }
}

extension AnalyticsEvent: Codable {}
