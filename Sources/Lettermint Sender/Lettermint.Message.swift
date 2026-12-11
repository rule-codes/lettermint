#if Email
    import Byte
    public import Email
    public import Lettermint

    extension Lettermint.Message {
        public init(_ letter: Email) throws(Email.Undelivered) {
            let text: String?
            let html: String?
            switch letter.body {
            case .text(let bytes, _):
                text = String(decoding: bytes.map(\.bitPattern), as: UTF8.self)
                html = nil

            case .html(let bytes, _):
                text = nil
                html = String(decoding: bytes.map(\.bitPattern), as: UTF8.self)

            case .multipart:
                throw Email.Undelivered("Lettermint takes a text or an HTML body, not a multipart one")
            }
            self.init(
                from: letter.from.description,
                to: letter.to.map(\.description),
                subject: letter.subject,
                text: text,
                html: html,
                replyTo: letter.replyTo.map { [$0.description] }
            )
        }
    }
#endif
