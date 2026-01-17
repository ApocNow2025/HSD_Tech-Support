import SwiftUI

struct CustomerDetailView: View {
    let customer: Customer

    var body: some View {
        List {
            Section("Contact") {
                LabeledContent("Office", value: customer.name)
                LabeledContent("Customer #", value: customer.customerNumber)
                LabeledContent("Phone", value: customer.phone)
                LabeledContent("Address", value: customer.address)
            }

            Section("Past Work Orders") {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Compressor pressure drop")
                        .font(.subheadline)
                    Text("Resolved: 12/14/25")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("Autoclave temp calibration")
                        .font(.subheadline)
                    Text("Resolved: 11/02/25")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Parts On Order") {
                if customer.activePartsOnOrder.isEmpty {
                    Text("No active parts on order.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(customer.activePartsOnOrder, id: \.self) { part in
                        Text(part)
                    }
                }
            }

            if !customer.notes.isEmpty {
                Section("Notes") {
                    Text(customer.notes)
                }
            }
        }
        .navigationTitle(customer.name)
        .scrollContentBackground(.hidden)
    }
}

#Preview {
    NavigationStack {
        CustomerDetailView(customer: Customer.sampleData()[0])
    }
}
