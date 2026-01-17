import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: WorkOrdersStore
    @State private var selectedTab: AppTab = .requests

    var body: some View {
        ZStack {
            // UNIVERSAL ROOT BACKGROUND
            AppBackground()
            
            TabView(selection: $selectedTab) {
                // TAB 1: Requests
                NavigationStack {
                    WorkOrderListView(store: store)
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                }
                .tabItem { Label("Requests", systemImage: "wrench.and.screwdriver") }
                .tag(AppTab.requests)

                // TAB 2: Inventory
                NavigationStack {
                    VanInventoryView(items: InventoryItem.sampleData())
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                }
                .tabItem { Label("Inventory", systemImage: "shippingbox") }
                .tag(AppTab.inventory)

                // TAB 3: Customers
                NavigationStack {
                    CustomerDatabaseView(customers: Customer.sampleData())
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                }
                .tabItem { Label("Customers", systemImage: "person.2") }
                .tag(AppTab.customers)

                // TAB 4: My Team
                NavigationStack {
                    MyTeamView(team: TeamMember.sampleData())
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                }
                .tabItem { Label("My Team", systemImage: "person.3") }
                .tag(AppTab.team)

                // TAB 5: Map My Day
                NavigationStack {
                    MapMyDayView()
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                }
                .tabItem { Label("Map My Day", systemImage: "map") }
                .tag(AppTab.map)

                // TAB 6: Calendar
                NavigationStack {
                    CalendarView(selectedTab: $selectedTab)
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                }
                .tabItem { Label("Calendar", systemImage: "calendar") }
                .tag(AppTab.calendar)

                // TAB 7: Resources
                NavigationStack {
                    TechResourcesView()
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                }
                .tabItem { Label("Resources", systemImage: "book") }
                .tag(AppTab.resources)
            }
        }
        .onAppear {
            // Force the underlying hosting view to be transparent
            UIView.appearance(whenContainedInInstancesOf: [UITabBarController.self]).backgroundColor = .clear
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(WorkOrdersStore.preview)
}