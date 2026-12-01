# lettermint

Use this package when a program sends its mail through Lettermint. `Lettermint.Sender` is an `Email.Sender` from swift-email: it turns each letter into the request swift-lettermint-co-api describes and posts it over an `HTTP.Client` from swift-http-client.

## Laws

- A letter with a text body is sent as `text`, and one with an HTML body as `html`. A multipart letter is refused with `Email.Undelivered`, and nothing is posted.
- The sender, the recipients and the reply address are written as their RFC 5322 text.
- The request is `POST https://api.lettermint.co/v1/send` with the token in `x-lettermint-token` and a JSON body.
- A client that cannot reach Lettermint, or an answer outside 2xx, leaves the letter undelivered.
