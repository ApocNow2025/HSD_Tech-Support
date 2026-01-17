import SwiftUI

struct TechResourcesView: View {
    var body: some View {
        List {
            Section("Quick Access") {
                ResourceRow(title: "Service Manuals", detail: "PDF library")
                ResourceRow(title: "SOPs", detail: "Standard operating procedures")
                ResourceRow(title: "Safety", detail: "Compliance checklists")
            }

            Section("Training") {
                ResourceRow(title: "Calibration Guides", detail: "Step-by-step workflows")
                ResourceRow(title: "Troubleshooting", detail: "Common fixes and tips")
            }
        }
        .navigationTitle("Tech Resources")
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color.clear)
    }
}

#Preview {
    NavigationStack {
        TechResourcesView()
    }
}

private struct ResourceRow: View {
    let title: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
            Text(detail)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
