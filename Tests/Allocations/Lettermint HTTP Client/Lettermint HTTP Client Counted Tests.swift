#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import HTTP
    import HTTP_Client
    import IETF_RFC_9110
    import Lettermint
    import Lettermint_HTTP_Client
    import Testing

    extension Allocations {
        @Test
        func `Client with the token`() {
            let network = HTTP.Client { _ throws(HTTP.Client.Error) in
                IETF.RFC.`9110`.Message.Response(status: .init(202), headers: [], content: [])
            }
            let token: Lettermint.Token = "secret"
            Self.record("Lettermint.client(token:over:)", expected: 18) {
                do throws(IETF.RFC.`9110`.Field.Error) {
                    Benchmark.consume(try Lettermint.client(token: token, over: network))
                } catch {}
            }
        }
    }
#endif
