import SwiftUI

struct LoggedInView: View {
    @Binding var isDarkMode: Bool
    let user: User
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
                    
                    NavigationLink(destination: DashboardView(user: user)) {
                        Text("Dashboard")
                            .font(.headline)
                            .padding(6)
                            .background(Color.pink)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal)
                    
                    NavigationLink(destination: ProductListView(isDarkMode: $isDarkMode, user: user)) {
                        Text("Inventory List")
                            .font(.headline)
                            .padding(6)
                            .background(Color.pink)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal)
                    if (user.role == "Admin") {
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
                    }
                    Spacer()
                    Spacer()
                    Spacer()
                    Spacer()
                    
                     Toggle("Dark Mode", isOn: $isDarkMode)
                         .toggleStyle(SwitchToggleStyle())
                         .padding()
                }
                
                
                
                DashboardView(user: user, showWelcomeOnAppear: true)
             
            }
            .preferredColorScheme(isDarkMode ? .dark : .light)
        }
    }

