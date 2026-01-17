import Foundation

struct WorkOrder: Identifiable, Hashable {
    enum Status: String, CaseIterable {
        case open = "Open"
        case inProgress = "In Progress"
        case completed = "Completed"
    }

    enum Priority: String, CaseIterable {
        case low = "Low"
        case normal = "Normal"
        case high = "High"
        case urgent = "Urgent"
    }

    var id: UUID
    var title: String
    var customerName: String
    var customerPhone: String
    var address: String
    var site: String
    var equipment: String
    var status: Status
    var priority: Priority
    var dueDate: Date?
    var notes: String
    var createdAt: Date
    var updatedAt: Date
}

extension WorkOrder {
    nonisolated static func sampleData() -> [WorkOrder] {
        let now = Date()
        return [
            WorkOrder(
                id: UUID(),
                title: "Compressor pressure drop",
                customerName: "Bright Smile Lab",
                customerPhone: "(555) 201-8877",
                address: "1200 Market St, San Francisco, CA",
                site: "Bright Smile Lab",
                equipment: "Air Compressor",
                status: .open,
                priority: .high,
                dueDate: Calendar.current.date(byAdding: .day, value: 1, to: now),
                notes: "Pressure falls after 20 minutes.",
                createdAt: now.addingTimeInterval(-86400),
                updatedAt: now
            ),
            WorkOrder(
                id: UUID(),
                title: "Autoclave temp calibration",
                customerName: "North Shore Dental",
                customerPhone: "(555) 334-7766",
                address: "88 Harbor Rd, Sausalito, CA",
                site: "North Shore Dental",
                equipment: "Autoclave",
                status: .inProgress,
                priority: .normal,
                dueDate: Calendar.current.date(byAdding: .day, value: 3, to: now),
                notes: "Verify temp sensor before cycle test.",
                createdAt: now.addingTimeInterval(-172800),
                updatedAt: now.addingTimeInterval(-3600)
            ),
            WorkOrder(
                id: UUID(),
                title: "Chair motor noise",
                customerName: "Oakridge Dental",
                customerPhone: "(555) 778-2211",
                address: "42 Lakeview Dr, Oakland, CA",
                site: "Oakridge Dental",
                equipment: "Operatory Chair",
                status: .completed,
                priority: .low,
                dueDate: nil,
                notes: "Replaced worn belt.",
                createdAt: now.addingTimeInterval(-604800),
                updatedAt: now.addingTimeInterval(-86400)
            )
        ]
    }
}
