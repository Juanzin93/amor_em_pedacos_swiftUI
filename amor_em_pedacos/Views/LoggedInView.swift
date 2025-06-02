import SwiftUI

struct LoggedInView: View {
    @Binding var isDarkMode: Bool
    var onLogout: () -> Void
    
    var body: some View {
           
            NavigationView {
                List {
                    
                    Button(action: {
                        onLogout()
                    }) {
                        Text("    Logout    ")
                            .font(.headline)
                            .padding(6)
                            .background(Color.pink)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal)
                    
                    NavigationLink(destination: DashboardView()) {
                        Text("Dashboard")
                            .font(.headline)
                            .padding(6)
                            .background(Color.pink)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal)
                    
                    NavigationLink(destination: ProductListView()) {
                        Text("Inventory List")
                            .font(.headline)
                            .padding(6)
                            .background(Color.pink)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal)
                    
                    NavigationLink(destination: AdminPanelView())  {
                        Text("Admin Panel")
                            .font(.headline)
                            .padding(6)
                            .background(Color.pink)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal)
                    
                    Spacer()
                    Spacer()
                    Spacer()
                    Spacer()
                    
                     Toggle("Dark Mode", isOn: $isDarkMode)
                         .toggleStyle(SwitchToggleStyle())
                         .padding()
                }
                
                
                
                Text("Welcome to the Dashboard")
                    .font(.title)
             
            }
        }
    }


struct LoggedInView_Previews: PreviewProvider {
    @State static var darkMode = false

    static var previews: some View {
        LoggedInView(isDarkMode: $darkMode, onLogout: {})
    }
}
