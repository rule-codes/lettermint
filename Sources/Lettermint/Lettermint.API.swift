public import HTTP
public import HTTP_Router_Interface
public import Interface
public import JSON
import JSON_Macros

extension Lettermint {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"], inputAttributes: "@Coded(nulls: .omitted)")
    @frozen public struct API: API.Interface, Sendable {
        public protocol Interface {
            func send(_ message: Lettermint.Message) async throws(Lettermint.Failure)
        }
    }
}

extension Lettermint.API: HTTP.Interface {}

extension Lettermint.API.Send.Input: JSON.Coded {}
