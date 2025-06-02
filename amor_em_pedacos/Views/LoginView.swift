import SwiftUI

struct LoginView: View {
    @Binding var isDarkMode: Bool
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var errorMessage: String? = nil

    var onLogin: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image("logo") // use the asset name or filename without extension
                .resizable()
                .scaledToFit()
                .padding()

            TextField("Username", text: $username)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)

            SecureField("Password", text: $password)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)

            HStack {
                Toggle("Dark Mode", isOn: $isDarkMode)
                    .toggleStyle(SwitchToggleStyle())
                    .padding(.leading)

                Spacer()

                Button(action: {
                    login()
                }) {
                    Text("Login")
                        .font(.headline)
                        .padding(6)
                        .frame(maxWidth: .infinity)
                        .background(Color.pink)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal)
            }
            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.subheadline)
                    .padding(.top, 5)
            }

            Spacer()
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }

    func login() {
        let userdata = DatabaseManager.shared.validateUser(username: username, password: password)
        if let user = userdata {
            errorMessage = nil
            print("Logging in with user: \(username)")
            print(user)
            onLogin()
        } else {
            print("Invalid username or password")
            errorMessage = "Invalid username or password."
        }
    }
}

	
// 🔍 Preview for LoginView
struct LoginView_Previews: PreviewProvider {
    @State static var darkMode = false

    static var previews: some View {
        LoginView(isDarkMode: $darkMode, onLogin: {})
    }
}
