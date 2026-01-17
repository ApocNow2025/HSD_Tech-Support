import SwiftUI

struct WorkOrderEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var workOrder: WorkOrder

    @State private var title: String = ""
    @State private var customerName: String = ""
    @State private var customerPhone: String = ""
    @State private var address: String = ""
    @State private var site: String = ""
    @State private var equipment: String = ""
    @State private var status: WorkOrder.Status = .open
    @State private var priority: WorkOrder.Priority = .normal
    @State private var dueDate: Date = Date()
    @State private var hasDueDate = false
    @State private var notes: String = ""

    var body: some View {
        Form {
            Section("Details") {
                TextField("Title", text: $title)
                TextField("Customer Name", text: $customerName)
                TextField("Customer Phone", text: $customerPhone)
                TextField("Address", text: $address)
                TextField("Site", text: $site)
                TextField("Equipment", text: $equipment)
            }

            Section("Status") {
                Picker("Status", selection: $status) {
                    ForEach(WorkOrder.Status.allCases, id: \.self) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                Picker("Priority", selection: $priority) {
                    ForEach(WorkOrder.Priority.allCases, id: \.self) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
            }

            Section("Due Date") {
                Toggle("Has Due Date", isOn: $hasDueDate)
                if hasDueDate {
                    DatePicker("Due", selection: $dueDate, displayedComponents: [.date])
                }
            }

            Section("Notes") {
                TextEditor(text: $notes)
                    .frame(minHeight: 120)
            }
        }
        .navigationTitle("Edit Work Order")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }
            }
        }
        .onAppear {
            title = workOrder.title
            customerName = workOrder.customerName
            customerPhone = workOrder.customerPhone
            address = workOrder.address
            site = workOrder.site
            equipment = workOrder.equipment
            status = workOrder.status
            priority = workOrder.priority
            if let dueDate = workOrder.dueDate {
                self.dueDate = dueDate
                hasDueDate = true
            } else {
                hasDueDate = false
            }
            notes = workOrder.notes
        }
    }

    private func save() {
        workOrder.title = title
        workOrder.customerName = customerName
        workOrder.customerPhone = customerPhone
        workOrder.address = address
        workOrder.site = site
        workOrder.equipment = equipment
        workOrder.status = status
        workOrder.priority = priority
        workOrder.dueDate = hasDueDate ? dueDate : nil
        workOrder.notes = notes
        workOrder.updatedAt = Date()
        dismiss()
    }
}

#Preview {
    WorkOrderEditView(workOrder: .constant(WorkOrder.sampleData()[0]))
}
