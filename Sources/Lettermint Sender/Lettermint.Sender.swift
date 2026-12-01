public import Byte
public import Email_Sending
public import Email_Standard
import EmailAddress_Standard
public import HTTP
public import HTTP_Client
public import Lettermint
import RFC_3986
public import RFC_9110

extension Lettermint {
    /// A sender that hands each letter to Lettermint's API over an HTTP client.
    ///
    /// A letter with a text or an HTML body is sent as that body. A multipart letter is refused, and so is any answer
    /// outside 2xx.
    public struct Sender: Email.Sender {
        /// The project's sending token.
        public let token: String

        /// The client the request goes out on.
        public let client: HTTP.Client

        public init(token: String, client: HTTP.Client) {
            self.token = token
            self.client = client
        }
    }
}

extension Lettermint.Sender {
    /// The request that sends `letter`, or ``Email/Undelivered`` when Lettermint cannot carry its body.
    public static func request(_ letter: Email, token: String) throws(Email.Undelivered) -> IETF.RFC.`9110`.Message.Request<[Byte]> {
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
        let send = Lettermint.Send(
            from: letter.from.description,
            to: letter.to.map(\.description),
            subject: letter.subject,
            text: text,
            html: html,
            replyTo: letter.replyTo?.description
        )
        return IETF.RFC.`9110`.Message.Request(
            method: .post,
            target: .resource(IETF.RFC.`3986`.URI(unchecked: "https://" + Lettermint.host + Lettermint.Send.path)),
            headers: [
                IETF.RFC.`9110`.Field(name: .init(unchecked: Lettermint.token), value: .init(unchecked: token)),
                IETF.RFC.`9110`.Field(name: .init(unchecked: "Content-Type"), value: .init(unchecked: "application/json")),
                IETF.RFC.`9110`.Field(name: .init(unchecked: "Accept"), value: .init(unchecked: "application/json")),
            ],
            content: send.bytes.map { Byte($0) }
        )
    }

    public func send(_ letter: Email) async throws(Email.Undelivered) {
        let request = try Self.request(letter, token: token)
        let response: IETF.RFC.`9110`.Message.Response<[Byte]>
        do throws(HTTP.Client.Error) {
            response = try await client.send(request)
        } catch {
            throw Email.Undelivered("Lettermint could not be reached: \(error)")
        }
        guard (200..<300).contains(response.status.code) else {
            throw Email.Undelivered("Lettermint answered \(response.status.code)")
        }
    }
}
