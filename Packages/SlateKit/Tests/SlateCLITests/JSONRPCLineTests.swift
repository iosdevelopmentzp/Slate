import Foundation
import Testing
@testable import SlateCLI

@Suite struct JSONRPCLineTests {
    @Test func readsTheMethodAndTheIDOfARequest() {
        let line = JSONRPCLine(#"{"jsonrpc":"2.0","id":7,"method":"tools/call"}"#)

        #expect(line.method == "tools/call")
        #expect(line.id == "7")
        #expect(line.isRequest)
        #expect(line.isResponse == false)
    }

    @Test func keepsAStringIDAsJSON() {
        let line = JSONRPCLine(#"{"jsonrpc":"2.0","id":"a/1","result":{}}"#)

        #expect(line.id == #""a/1""#)
        #expect(line.isResponse)
    }

    @Test func aNotificationIsNeitherRequestNorResponse() {
        let line = JSONRPCLine(#"{"jsonrpc":"2.0","method":"notifications/initialized"}"#)

        #expect(line.isRequest == false)
        #expect(line.isResponse == false)
    }

    @Test func textThatIsNotJSONHasNoMethodAndNoID() {
        let line = JSONRPCLine("hello")

        #expect(line.method == nil)
        #expect(line.id == nil)
    }

    @Test func anErrorAnswerUsesTheIDAndEscapesTheMessage() throws {
        let text = JSONRPCLine.error(id: #""x""#, message: #"Say "hi""#)
        let object = try #require(try JSONSerialization.jsonObject(with: Data(text.utf8)) as? [String: Any])
        let error = try #require(object["error"] as? [String: Any])

        #expect(object["id"] as? String == "x")
        #expect(error["message"] as? String == #"Say "hi""#)
    }
}
