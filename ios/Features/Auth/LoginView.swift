import SwiftUI

struct LoginView: View {
    @State private var email: String = ""
    @State private var password: String = ""

    var body: some View {
        Form {
            Section(header: Text("Sign In")) {
                TextField("Email", text: $email)
                    .textContentType(.username)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                SecureField("Password", text: $password)
            }
            Button("Login") {
                // TODO: call AuthService.login
            }
        }
        .navigationTitle("Login")
    }
}

#Preview {
    LoginView()
}
