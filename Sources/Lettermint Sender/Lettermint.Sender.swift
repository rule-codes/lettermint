#if Email
    public import Email
    public import Email_Sending
    public import HTTP
    public import HTTP_Client
    import HTTP_Client_Interface
    import IETF_RFC_9110
    public import Lettermint
    import Lettermint_HTTP_Client

    extension Lettermint {
        public struct Sender: Email.Sender {
            public let api: Lettermint.API

            public init(_ api: Lettermint.API) {
                self.api = api
            }
        }
    }

    extension Lettermint.Sender {
        public init(token: String, client: HTTP.Client) {
            do throws(IETF.RFC.`9110`.Field.Error) {
                self.init(Lettermint.API(over: try Lettermint.client(token: Lettermint.Token(token), over: client)))
            } catch {
                self.init(Lettermint.API(send: { _ throws(Lettermint.Failure) in throw .unreachable }))
            }
        }

        public func send(_ letter: Email) async throws(Email.Undelivered) {
            let message = try Lettermint.Message(letter)
            do throws(Lettermint.Failure) {
                try await api.send(message)
            } catch {
                switch error {
                case .refused(let status): throw Email.Undelivered("Lettermint answered \(status.code)")
                case .unreachable: throw Email.Undelivered("Lettermint could not be reached")
                case .unreadable: throw Email.Undelivered("Lettermint answered what does not read")
                }
            }
        }
    }
#endif
