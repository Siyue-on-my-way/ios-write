import Foundation

enum AppEnvironment {
    static var baseURL: URL {
        let bundle = Bundle.main
        if let base = bundle.object(forInfoDictionaryKey: "API_BASE_URL") as? String,
           let url = URL(string: base) {
            return url
        }
        // Fallback to localhost
        return URL(string: "http://localhost:8000")!
    }
}
