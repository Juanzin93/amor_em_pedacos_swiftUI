// 3) LoginView signature updated to pass back all 8 fields:
import SwiftUI

struct LoginView: View {
    @Binding var isDarkMode: Bool
    // eight parameters now
    var onLogin: (
        _ id: Int64,
        _ firstName: String,
        _ lastName: String,
        _ username: String,
        _ password: String,
        _ role: String,
        _ sector: String,
        _ salary: Double
    ) -> Void

    @State private var username = ""
    @State private var password = ""
    @State private var errorMessage: String?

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
                .onSubmit {
                    login()
                }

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
        // pretend your DB returns a model with all these fields:
        if let dbUser = DatabaseManager.shared.validateUser(username: username, password: password) {
            errorMessage = nil
            onLogin(
                dbUser.id,
                dbUser.firstName,
                dbUser.lastName,
                dbUser.username,
                dbUser.password,
                dbUser.role,
                dbUser.sector,
                dbUser.salary
            )
        } else {
            errorMessage = "Invalid username or password."
        }
    }
}
