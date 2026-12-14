import Foundation
import OpenClawProtocol

/// The gateway sends a challenge before the client sends its connect request.
/// Replying with hello-ok first would leave the channel waiting for a nonce.
enum GatewayHandshakeFixture {
    static var challenge: URLSessionWebSocketTask.Message {
        .string(#"{"type":"event","event":"connect.challenge","payload":{"nonce":"test-nonce","ts":1}}"#)
    }

    static func helloOK(id: String) -> URLSessionWebSocketTask.Message {
        let json = """
        {
          "type": "res",
          "id": "\(id)",
          "ok": true,
          "payload": {
            "type": "hello-ok",
            "protocol": \(GATEWAY_PROTOCOL_VERSION),
            "server": { "version": "test", "connId": "test" },
            "features": { "methods": [], "events": [] },
            "snapshot": {
              "presence": [ { "ts": 1 } ],
              "health": {},
              "stateVersion": { "presence": 0, "health": 0 },
              "uptimeMs": 0
            },
            "policy": { "maxPayload": 1, "maxBufferedBytes": 1, "tickIntervalMs": 30000 }
          }
        }
        """
        return .data(Data(json.utf8))
    }
}
