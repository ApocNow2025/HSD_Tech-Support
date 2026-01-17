import Foundation

struct InventoryItem: Identifiable, Hashable {
    var id: UUID
    var name: String
    var quantity: Int
}

extension InventoryItem {
    static func sampleData() -> [InventoryItem] {
        [
            InventoryItem(id: UUID(), name: "Vacuum Pump Filter", quantity: 4),
            InventoryItem(id: UUID(), name: "Handpiece O-Ring", quantity: 12),
            InventoryItem(id: UUID(), name: "Autoclave Gasket", quantity: 2)
        ]
    }
}
