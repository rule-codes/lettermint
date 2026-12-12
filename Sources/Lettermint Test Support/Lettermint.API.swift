public import Interface_Test_Support
public import Lettermint

extension Lettermint.API {
    public static func holding(_ sent: Interface::Interface.Recording<Lettermint.Message>) -> Self {
        Self(send: { input throws(Lettermint.Failure) in
            guard !input.message.to.isEmpty, input.message.text != nil || input.message.html != nil else {
                throw .refused(.unprocessableContent)
            }
            sent.record(input.message)
        })
    }

    public static func served(_ api: Lettermint.API) -> @Sendable (HTTP.Router.Request) async -> HTTP.Router.Response {
        { request in await HTTP.answer(request, with: api) }
    }
}
