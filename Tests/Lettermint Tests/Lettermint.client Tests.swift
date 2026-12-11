#if HTTPClient
    import Byte
    import HTTP
    import HTTP_Client
    import HTTP_Client_Interface
    import HTTP_Router
    import HTTP_Router_Interface
    import IETF_RFC_9110
    import Lettermint
    import Lettermint_HTTP_Client
    import Synchronization
    import Testing

    extension Lettermint.Token {
        @Suite
        struct Test {
            @Suite
            struct Integration {}
        }
    }

    extension Lettermint.Token.Test.Integration {
        static let message = Lettermint.Message(from: "sender@example.com", to: ["person@example.com"], subject: "Code: 1234", text: "Hello.")

        @Test
        func `the client sends to Lettermint's origin with the token, and the router reads the request back as the same message`() async throws {
            let asked = Mutex<[HTTP.Router.Request]>([])
            let received = Mutex<[Lettermint.Message]>([])
            let fake = Lettermint.API(send: { input in received.withLock { $0.append(input.message) } })
            let network = HTTP.Client.answered { request in
                asked.withLock { $0.append(request) }
                return await HTTP.answer(request, with: fake)
            }
            let lettermint = Lettermint.API(over: try Lettermint.client(token: "secret", over: network))

            try await lettermint.send(Self.message)

            let request = try #require(asked.withLock { $0.first })
            #expect(request.target.reference == "https://api.lettermint.co/v1/send")
            #expect(request.headers[Lettermint.Token.field].first?.text == "secret")
            #expect(request.headers[.contentType].first?.text == "application/json")
            #expect(received.withLock { $0 } == [Self.message])
        }
    }
#endif
