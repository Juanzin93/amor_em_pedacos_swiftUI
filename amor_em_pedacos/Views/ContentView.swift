import SwiftUI

struct ContentView: View {
    @State private var isLoggedIn = false
    @State private var isDarkMode = false
    @State private var user: User? = nil     // ← now owns the logged-in user

    var body: some View {
        Group {
            if isLoggedIn, let user = user {
                LoggedInView(
                    isDarkMode: $isDarkMode,
                    user: user,
                    onLogout: {
                        isLoggedIn = false
                        self.user = nil
                    }
                )
            } else {
                LoginView(
                    isDarkMode: $isDarkMode,
                    onLogin: { id, firstName, lastName, username, password, role, sector, salary  in
                        // Create your User value from the DB result
                        self.user = User(
                            id: id,
                            firstName: firstName,
                            lastName: lastName,
                            username: username,
                            password: password,
                            role: role,
                            sector: sector,
                            salary: salary
                            
                            
                        )
                        isLoggedIn = true
                    }
                )
            }
        }
    }
}
