public import Lettermint

extension Lettermint.API {
    @frozen
    public enum Laws {}
}

extension Lettermint.API.Laws {
    public static func reads(_ call: Lettermint.API.Call) throws(HTTP.Router.Error) -> Bool {
        try HTTP.Law.reads(call, with: Lettermint.API.router)
    }

    public static func answers(_ message: Lettermint.Message, as implementation: Lettermint.API) async -> Bool {
        let client = Lettermint.API(sending: Lettermint.API.served(implementation))
        return await refusal(of: message, by: implementation) == refusal(of: message, by: client)
    }

    private static func refusal(of message: Lettermint.Message, by lettermint: Lettermint.API) async -> Lettermint.Failure? {
        do throws(Lettermint.Failure) {
            try await lettermint.send(message)
            return nil
        } catch {
            return error
        }
    }
}
