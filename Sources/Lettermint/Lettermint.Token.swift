public import IETF_RFC_9110

extension Lettermint {
    @frozen public struct Token: RawRepresentable, Hashable, Sendable {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension Lettermint.Token: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) {
        self.init(rawValue: value)
    }
}

extension Lettermint.Token: LosslessStringConvertible {
    public init(_ description: String) {
        self.init(rawValue: description)
    }

    public var description: String { rawValue }
}

extension Lettermint.Token {
    public static var field: IETF.RFC.`9110`.Field.Name { .init(unchecked: "x-lettermint-token") }
}
