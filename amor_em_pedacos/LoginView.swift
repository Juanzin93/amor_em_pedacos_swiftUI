import SwiftUI

struct ContentView: View {
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var isDarkMode: Bool = false

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Text("Amor Em Pedacos")
                .font(.largeTitle)
                .fontWeight(.bold)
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
                .buttonStyle(PlainButtonStyle()) // Removes default white background
                .padding(.horizontal)

            }

            Spacer()
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }

    func login() {
        // TODO: Add authentication logic here
        print("Logging in with user: \(username)")
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
