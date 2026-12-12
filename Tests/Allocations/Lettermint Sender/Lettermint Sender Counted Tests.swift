#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Email
    import HTTP
    import HTTP_Client
    import IETF_RFC_5322
    import IETF_RFC_9110
    import Lettermint_Sender
    import Testing

    extension Allocations {
        @Test
        func `Sender of a text letter`() async throws {
            let letter = try Email(
                to: [Email.Address("person@example.com")],
                from: Email.Address("sender@example.com"),
                subject: "Code: 1234",
                text: "Hello.",
                date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_609_459_200)
            )
            let network = HTTP.Client { _ throws(HTTP.Client.Error) in
                IETF.RFC.`9110`.Message.Response(status: .init(202), headers: [], content: [])
            }
            let api = Lettermint.API(send: { _ throws(Lettermint.Failure) in })
            let sender = Lettermint.Sender(api)
            Self.record("Lettermint.Message.init(_:)", expected: 4) {
                do throws(Email.Undelivered) {
                    Benchmark.consume(try Lettermint.Message(letter))
                } catch {}
            }
            Self.record("Lettermint.Sender.init(_:)", expected: 0) { Benchmark.consume(Lettermint.Sender(api)) }
            Self.record("Lettermint.Sender.init(token:client:)", expected: 20) {
                Benchmark.consume(Lettermint.Sender(token: "secret", client: network))
            }
            Self.record("Lettermint.Sender.send(_:)", expected: 5) {
                do throws(Email.Undelivered) {
                    try await sender.send(letter)
                } catch {}
            }
        }
    }
#endif
