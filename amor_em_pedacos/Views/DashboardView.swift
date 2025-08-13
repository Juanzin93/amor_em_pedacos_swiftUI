import SwiftUI

struct DashboardView: View {
    
    let user: User
    let showWelcomeOnAppear: Bool   // ← new flag
    
    @State private var showWelcome: Bool
    @State private var changeLogs: [ChangeLog] = []
    
    // Initialize `showWelcome` state based on the flag
    init(user: User, showWelcomeOnAppear: Bool = false) {
        self.user = user
        self.showWelcomeOnAppear = showWelcomeOnAppear
        self._showWelcome = State(initialValue: showWelcomeOnAppear)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            
            if showWelcome {
                Spacer()
                
                Text("Welcome \(user.firstName) \(user.lastName)")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primary)
                    .transition(.opacity)
                    .animation(.easeInOut(duration: 1), value: showWelcome)
                
                Spacer()
            } else {
                // Recent Changes Header
                Text("Recent Changes")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(changeLogs) { log in
                            VStack(alignment: .leading) {
                                Text("\(log.user) changed \(log.product) from \(log.oldAmount) to \(log.newAmount)")
                                    .font(.subheadline)
                                    .foregroundColor(.primary)
                                Text(log.timestamp, style: .date)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(8)
                            .background(
                                Color(NSColor.controlBackgroundColor).opacity(0.8)
                            )
                            .cornerRadius(8)
                        }
                    }
                    .padding()
                }
                .background(
                    Color(NSColor.windowBackgroundColor).opacity(0.95)
                )
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 2)
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .onAppear {
            if showWelcomeOnAppear {
                // Fade welcome text after 2 seconds only on first login
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation {
                        self.showWelcome = false
                    }
                }
            }
            
            // Load logs
            self.changeLogs = DatabaseManager.shared.fetchChangeLogs()
        }
    }
}
