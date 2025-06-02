import SwiftUI

struct ContentView: View {
    @State private var isLoggedIn = false
    @State private var isDarkMode = false

    var body: some View {
        if isLoggedIn {
            LoggedInView(isDarkMode: $isDarkMode, onLogout: {
                isLoggedIn = 	false
            })
        } else {
            LoginView(isDarkMode: $isDarkMode, onLogin: {
                isLoggedIn = true
            })
        }
    }
}


struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
