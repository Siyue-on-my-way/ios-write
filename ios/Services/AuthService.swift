import Foundation

final class AuthService: ObservableObject {
    private let api: APIClient
    private let keychain = KeychainStore(service: "com.siyue.write")

    @Published private(set) var token: String?

    init(api: APIClient) {
        self.api = api
        self.token = try? keychain.get("auth_token")
    }

    func login(email: String, password: String) async throws {
        // TODO: implement with backend endpoint
        let fakeToken = "demo-token"
        token = fakeToken
        try keychain.set(fakeToken, for: "auth_token")
    }

    func logout() {
        token = nil
        try? keychain.remove("auth_token")
    }
}
