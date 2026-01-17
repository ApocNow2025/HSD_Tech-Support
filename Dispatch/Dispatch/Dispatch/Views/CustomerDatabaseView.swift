import SwiftUI

struct CustomerDatabaseView: View {
    let customers: [Customer]
    @State private var searchText = ""

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Search Customers")
                        .font(.headline)
                    Text("Find by name, JDE #, address, or phone.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 6)
            }

            Section("Recent") {
                ForEach(filteredCustomers.prefix(2)) { customer in
                    NavigationLink {
                        CustomerDetailView(customer: customer)
                    } label: {
                        customerRow(customer)
                    }
                }
            }

            if searchText.isEmpty {
                Section {
                    Text("Search to load a customer record.")
                        .foregroundStyle(.secondary)
                }
            } else if filteredCustomers.isEmpty {
                Section {
                    Text("No customers matched your search.")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Customer Database")
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color.clear)
        .searchable(text: $searchText, prompt: "Search customers")
    }

    private var filteredCustomers: [Customer] {
        if searchText.isEmpty {
            return customers
        }
        return customers.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.customerNumber.localizedCaseInsensitiveContains(searchText) ||
            $0.address.localizedCaseInsensitiveContains(searchText)
            || $0.phone.localizedCaseInsensitiveContains(searchText)
        }
    }

    private func customerRow(_ customer: Customer) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(customer.name)
                .font(.headline)
            Text("JDE #\(customer.customerNumber)")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(customer.address)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(customer.phone)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    NavigationStack {
        CustomerDatabaseView(customers: Customer.sampleData())
    }
}
