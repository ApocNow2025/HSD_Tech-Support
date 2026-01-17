import SwiftUI

struct WorkOrderListView: View {
    @ObservedObject var store: WorkOrdersStore
    @State private var searchText = ""
    @State private var selectedFilter: WorkOrderFilter = .all

    enum WorkOrderFilter: String, CaseIterable, Identifiable {
        case all = "All"
        case open = "Open"
        case inProgress = "In Progress"
        case completed = "Completed"

        var id: String { rawValue }
    }

    var body: some View {
        VStack(spacing: 0) {
            Picker("Filter", selection: $selectedFilter) {
                ForEach(WorkOrderFilter.allCases) { filter in
                    Text(filter.rawValue).tag(filter)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.top, 8)

            List {
                Section {
                    ForEach(filteredIndices, id: \.self) { index in
                        let workOrderBinding = $store.workOrders[index]
                        NavigationLink {
                            WorkOrderDetailView(workOrder: workOrderBinding, onComplete: {
                                store.markComplete(store.workOrders[index])
                            })
                        } label: {
                            WorkOrderRowView(order: store.workOrders[index])
                        }
                    }
                } header: {
                    HStack {
                        Text("Assigned")
                        Spacer()
                        Text("\(filteredCount) total")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color.clear)
        }
        .navigationTitle("Service Requests")
        .searchable(text: $searchText, prompt: "Search by customer or equipment")
        .background(Color.clear)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add work order")
            }
        }
    }

    private var filteredCount: Int {
        store.workOrders.filter { matchesFilter($0) }.count
    }

    private var filteredIndices: [Int] {
        store.workOrders.indices.filter { matchesFilter(store.workOrders[$0]) }
    }

    private func matchesFilter(_ workOrder: WorkOrder) -> Bool {
        let matchesSearch = searchText.isEmpty ||
            workOrder.customerName.localizedCaseInsensitiveContains(searchText) ||
            workOrder.title.localizedCaseInsensitiveContains(searchText) ||
            workOrder.equipment.localizedCaseInsensitiveContains(searchText)

        let matchesStatus: Bool
        switch selectedFilter {
        case .all:
            matchesStatus = true
        case .open:
            matchesStatus = workOrder.status == .open
        case .inProgress:
            matchesStatus = workOrder.status == .inProgress
        case .completed:
            matchesStatus = workOrder.status == .completed
        }

        return matchesSearch && matchesStatus
    }
}

#Preview {
    NavigationStack {
        WorkOrderListView(store: WorkOrdersStore.preview)
    }
}
