import Combine
import Foundation

@MainActor
final class WorkOrdersStore: ObservableObject {
    @Published var workOrders: [WorkOrder]

    init(workOrders: [WorkOrder] = WorkOrder.sampleData()) {
        self.workOrders = workOrders
    }

    func markComplete(_ workOrder: WorkOrder) {
        update(workOrderID: workOrder.id) { current in
            current.status = .completed
            current.updatedAt = Date()
        }
    }

    func update(workOrderID: UUID, mutation: (inout WorkOrder) -> Void) {
        guard let index = workOrders.firstIndex(where: { $0.id == workOrderID }) else { return }
        var updated = workOrders[index]
        mutation(&updated)
        updated.updatedAt = Date()
        workOrders[index] = updated
    }
}

extension WorkOrdersStore {
    static let preview = WorkOrdersStore()
}
