import Foundation

@main
struct RealConfigSmoke {
    @MainActor static func main() async throws {
        let fm = FileManager.default
        let temp = fm.temporaryDirectory.appendingPathComponent("lightproxy-realtest-" + UUID().uuidString)
        try fm.createDirectory(at: temp, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        defer { try? fm.removeItem(at: temp) }
        let store = ProfileStore(directory: temp.appendingPathComponent("profile"))
        _ = try store.importSparkle()
        let engine = MihomoEngine(supportDirectory: temp.appendingPathComponent("runtime"))
        defer { engine.stop() }
        try await engine.start(configurationURL: store.configURL)
        guard engine.state == .running, !engine.groups.isEmpty, await engine.isProxyAvailable() else {
            throw NSError(domain: "LightProxyTest", code: 1)
        }
        let runtime = temp.appendingPathComponent("runtime")
        guard let enumerator = fm.enumerator(at: runtime, includingPropertiesForKeys: nil),
              let generated = (enumerator.allObjects as? [URL])?.first(where: { $0.lastPathComponent == "config.json" }) else {
            throw NSError(domain: "LightProxyTest", code: 2)
        }
        let configuration = try JSONSerialization.jsonObject(with: Data(contentsOf: generated)) as! [String: Any]
        let request = try ServiceWire.startRequest(configuration: configuration, files: [:], tun: true, port: 12345, mode: engine.mode)
        precondition(JSONSerialization.isValidJSONObject(request))
        let encoded = try JSONSerialization.data(withJSONObject: request)
        let decoded = try JSONSerialization.jsonObject(with: encoded) as! [String: Any]
        precondition((decoded["configuration"] as? [String: Any])?["mode"] is String)
        print("PASS: real configuration launch and TUN start request serialization without secrets in output")
        engine.stop()
    }
}
