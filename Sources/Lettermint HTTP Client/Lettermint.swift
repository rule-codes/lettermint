#if HTTPClient
    public import HTTP
    public import HTTP_Client
    public import IETF_RFC_3986
    public import IETF_RFC_9110
    public import Lettermint

    extension Lettermint {
        public static func client(token: Lettermint.Token, over client: HTTP.Client) throws(IETF.RFC.`9110`.Field.Error) -> HTTP.Client {
            client
                .origin(IETF.RFC.`3986`.URI(unchecked: "https://api.lettermint.co"))
                .header(IETF.RFC.`9110`.Field(name: Lettermint.Token.field, value: try .init(token.description)))
                .header(IETF.RFC.`9110`.Field(name: .init(unchecked: "Accept"), value: .init(unchecked: "application/json")))
        }
    }
#endif
