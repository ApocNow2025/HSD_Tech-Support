import SwiftUI

struct WorkOrderDetailView: View {
    @Binding var workOrder: WorkOrder
    let onComplete: () -> Void

    @State private var showingEdit = false

    var body: some View {
        Form {
            Section("Overview") {
                LabeledContent("Status", value: workOrder.status.rawValue)
                LabeledContent("Priority", value: workOrder.priority.rawValue)
                LabeledContent("Customer", value: workOrder.customerName)
                LabeledContent("Phone", value: workOrder.customerPhone)
                LabeledContent("Address", value: workOrder.address)
                LabeledContent("Equipment", value: workOrder.equipment)
                if let dueDate = workOrder.dueDate {
                    LabeledContent("Due", value: dueDate.formatted(date: .abbreviated, time: .omitted))
                }
            }

            Section("Quick Actions") {
                Button("Call Customer") {
                }
                Button("Open in Maps") {
                }
                Button("Add Photo") {
                }
            }

            Section("Notes") {
                Text(workOrder.notes.isEmpty ? "No notes" : workOrder.notes)
                    .foregroundStyle(workOrder.notes.isEmpty ? .secondary : .primary)
            }

            Section {
                Button("Mark Complete") {
                    onComplete()
                }
                .disabled(workOrder.status == .completed)
            }
        }
        .navigationTitle(workOrder.title)
        .scrollContentBackground(.hidden)
        .toolbar {
            Button("Edit") {
                showingEdit = true
            }
        }
        .sheet(isPresented: $showingEdit) {
            NavigationStack {
                WorkOrderEditView(workOrder: $workOrder)
            }
        }
    }
}

#Preview {
    WorkOrderDetailView(workOrder: .constant(WorkOrder.sampleData()[0]), onComplete: {})
}
