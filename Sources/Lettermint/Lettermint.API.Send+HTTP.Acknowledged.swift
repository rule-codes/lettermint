public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
import HTTP_Router_JSON
import IETF_RFC_9110

extension Lettermint.API.Send: HTTP.Acknowledged {
    public static var route: HTTP.Route<Input> {
        .post
        "v1/send"
        HTTP.Body.json(Lettermint.Message.self)
    }
}
