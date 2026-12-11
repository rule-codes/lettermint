# lettermint

Use this package when a program sends its mail through Lettermint, and you want the call as one typed value. `Lettermint.API` is the root interface, with one operation: `send` takes a `Lettermint.Message`. Build the client with `Lettermint.API(over: try Lettermint.client(token: token, over: transport))` from the product `Lettermint HTTP Client`, with the trait `HTTPClient`. `Lettermint.Sender`, in the product `Lettermint Sender` with the trait `Email`, is an `Email.Sender` from email over that interface: `Lettermint.Sender(api)`, or `Lettermint.Sender(token:client:)` over an `HTTP.Client` from http-client.

The package follows the pattern of [stripe](https://github.com/rule-codes/stripe): one requirement in the `@Interface` protocol and one typed route per operation, the coders by macro, and the failure once for the vendor. The router, the client, an answer for a server or a fake, and the test doubles follow from those.

## Laws

- `Lettermint.API.router` prints `.send(message)` as `POST /v1/send` with the message as a JSON body, and reads the request back as the same call. A member that is `nil` is left out. The reply address is written as `reply_to`, a list.
- `send` has no output: any response that is not a refusal is success. A response with a status from 400 to 599 is `Lettermint.Failure.refused` with the status. A send that throws is `unreachable`.
- `Lettermint.client(token:over:)` resolves each target against `https://api.lettermint.co`, sets the token in `x-lettermint-token` and asks for JSON. It throws when the token cannot be a field value.
- `Lettermint.Message(letter)` writes a letter with a text body as `text`, and one with an HTML body as `html`. The sender, the recipients and the reply address are written as their RFC 5322 text. A multipart letter is refused with `Email.Undelivered`, and nothing is sent.
- `Lettermint.Sender` leaves a letter undelivered when Lettermint refuses it or cannot be reached. `Lettermint.Sender(token:client:)` with a token that cannot be a field value makes a sender that reaches nobody.
