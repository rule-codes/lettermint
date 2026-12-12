#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import HTTP
    import HTTP_Router
    import IETF_RFC_9110
    import Lettermint
    import Testing

    extension Allocations {
        @Test
        func `Route, failures and the refusal coder`() {
            let refusal = Lettermint.Failure.Refusal()
            let refused = HTTP.Router.Response(status: .unprocessableContent, headers: [], content: nil)
            Self.record("Lettermint.API.Send.route", expected: 9) { Benchmark.consume(Lettermint.API.Send.route) }
            Self.record("Lettermint.Failure.unreachable(_:)", expected: 0) {
                Benchmark.consume(Lettermint.Failure.unreachable(Lettermint.Failure.unreadable))
            }
            Self.record("Lettermint.Failure.unreadable(_:)", expected: 0) {
                Benchmark.consume(Lettermint.Failure.unreadable(HTTP.Router.Error.mismatch))
            }
            Self.record("Lettermint.Failure.Refusal.parse(_:)", expected: 0) {
                var response = refused
                do throws(HTTP.Router.Error) {
                    Benchmark.consume(try refusal.parse(&response))
                } catch {}
            }
            Self.record("Lettermint.Failure.Refusal.serialize(_:into:)", expected: 0) {
                var response = refused
                do throws(HTTP.Router.Error) {
                    try refusal.serialize(.refused(.badRequest), into: &response)
                } catch {}
                Benchmark.consume(response)
            }
        }
    }
#endif
