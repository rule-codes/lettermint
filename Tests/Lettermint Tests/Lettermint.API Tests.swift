import Byte
import HTTP
import HTTP_Router
import HTTP_Router_Interface
import IETF_RFC_9110
import Lettermint
import Testing

extension Lettermint.API {
    @Suite
    struct Test {
        @Suite
        struct Unit {}
    }
}

extension Lettermint.API.Test.Unit {
    static let message = Lettermint.Message(from: "sender@example.com", to: ["person@example.com"], subject: "Code: 1234", text: "Hello.", replyTo: ["help@example.com"])

    @Test
    func `a send is printed as a POST of the message as JSON`() throws {
        let request = try Lettermint.API.router.request(for: .send(Self.message))

        #expect(request.method == .post)
        #expect(request.target.reference == "/v1/send")
        #expect(
            String(decoding: (request.content ?? []).map(\.bitPattern), as: UTF8.self)
                == #"{"from":"sender@example.com","to":["person@example.com"],"subject":"Code: 1234","text":"Hello.","reply_to":["help@example.com"]}"#
        )
    }

    @Test
    func `a refusal is the status Lettermint answered`() async {
        let lettermint = Lettermint.API(sending: { _ in HTTP.Router.Response(status: .unprocessableContent) })

        await #expect(throws: Lettermint.Failure.refused(.unprocessableContent)) { try await lettermint.send(Self.message) }
    }
}
