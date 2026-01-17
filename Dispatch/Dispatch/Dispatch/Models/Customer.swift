import Foundation

struct Customer: Identifiable, Hashable {
    var id: UUID
    var name: String
    var customerNumber: String
    var phone: String
    var address: String
    var notes: String
    var activePartsOnOrder: [String]
}

extension Customer {
    static func sampleData() -> [Customer] {
        [
            Customer(
                id: UUID(),
                name: "Bright Smile Lab",
                customerNumber: "JDE-10291",
                phone: "(555) 201-8877",
                address: "1200 Market St, San Francisco, CA",
                notes: "Prefers morning visits.",
                activePartsOnOrder: ["Compressor filter", "Vacuum pump gasket"]
            ),
            Customer(
                id: UUID(),
                name: "North Shore Dental",
                customerNumber: "JDE-11034",
                phone: "(555) 334-7766",
                address: "88 Harbor Rd, Sausalito, CA",
                notes: "Requires badge access.",
                activePartsOnOrder: []
            )
        ]
    }
}
