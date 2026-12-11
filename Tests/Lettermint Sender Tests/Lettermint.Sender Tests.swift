#if Email
    import Byte
    import Email
    import HTTP
    import HTTP_Client
    import IETF_RFC_5322
    import IETF_RFC_9110
    import Lettermint_Sender
    import Synchronization
    import Testing

    @Suite
    struct `Lettermint.Sender Tests` {
        static func letter() throws -> Email {
            try Email(
                to: [Email.Address("person@example.com")],
                from: Email.Address("sender@example.com"),
                subject: "Code: 1234",
                text: "Hello.",
                date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200)
            )
        }

        final class Seen: Sendable {
            let requests = Mutex<[IETF.RFC.`9110`.Message.Request<[Byte]>]>([])
        }

        static func answering(_ code: Int, into seen: Seen) -> HTTP.Client {
            HTTP.Client { request throws(HTTP.Client.Error) in
                seen.requests.withLock { $0.append(request) }
                return IETF.RFC.`9110`.Message.Response(status: .init(code), headers: [], content: [])
            }
        }

        @Test
        func `a text letter is posted as JSON to Lettermint with the token`() async throws {
            let seen = Seen()
            try await Lettermint.Sender(token: "secret", client: Self.answering(202, into: seen)).send(Self.letter())
            let request = try #require(seen.requests.withLock { $0.first })
            #expect(request.method == .post)
            #expect(request.headers.contains { $0.name.description.lowercased() == "x-lettermint-token" && $0.value.description == "secret" })
            let body = String(decoding: (request.content ?? []).map(\.bitPattern), as: UTF8.self)
            #expect(body == #"{"from":"sender@example.com","to":["person@example.com"],"subject":"Code: 1234","text":"Hello."}"#)
        }

        @Test
        func `an answer outside 2xx leaves the letter undelivered`() async throws {
            let seen = Seen()
            await #expect(throws: Email.Undelivered.self) {
                try await Lettermint.Sender(token: "secret", client: Self.answering(422, into: seen)).send(Self.letter())
            }
        }
    }
#endif
