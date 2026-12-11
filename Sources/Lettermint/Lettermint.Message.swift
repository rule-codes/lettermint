public import JSON
public import JSON_Macros

extension Lettermint {
    @Coded(keys: .snake, nulls: .omitted)
    @frozen public struct Message: JSON.Coded, Hashable, Sendable {
        // swift-linter:disable:next raw concept
        // REASON: Lettermint takes the sender as RFC 5322 text, with or without a display name (https://docs.lettermint.co/api-reference/email/send).
        public var from: String
        public var to: [String]
        public var subject: String
        public var text: String?
        public var html: String?
        public var replyTo: [String]?

        public init(from: String, to: [String], subject: String, text: String? = nil, html: String? = nil, replyTo: [String]? = nil) {
            self.from = from
            self.to = to
            self.subject = subject
            self.text = text
            self.html = html
            self.replyTo = replyTo
        }
    }
}
