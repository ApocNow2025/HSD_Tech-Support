import SwiftUI

struct VanInventoryView: View {
    let items: [InventoryItem]

    var body: some View {
        List {
            Section {
                HStack {
                    InventoryMetric(title: "Total Items", value: "\(items.count)")
                    InventoryMetric(title: "Low Stock", value: "\(lowStockCount)")
                    InventoryMetric(title: "Backorder", value: "1")
                }
                .padding(.vertical, 4)
            }

            Section("Parts") {
                ForEach(items) { item in
                    HStack {
                        Text(item.name)
                            .foregroundStyle(.white)
                        Spacer()
                        Text("Qty \(item.quantity)")
                            .foregroundStyle(item.quantity <= 2 ? .orange : .white.opacity(0.8))
                    }
                    .listRowBackground(Color.white.opacity(0.1))
                }
            }
        }
        .navigationTitle("Van Inventory")
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color.clear)
    }

    private var lowStockCount: Int {
        items.filter { $0.quantity <= 2 }.count
    }
}

#Preview {
    NavigationStack {
        VanInventoryView(items: InventoryItem.sampleData())
    }
}

private struct InventoryMetric: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.headline)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
