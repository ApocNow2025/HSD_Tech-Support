import SwiftUI

struct WorkOrderRowView: View {
    let order: WorkOrder

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(order.title)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(order.customerName)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
                Text(order.address)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                Text(order.status.rawValue)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor.opacity(0.3))
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
                Text(order.priority.rawValue)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .padding(.vertical, 4)
        .listRowBackground(Color.white.opacity(0.1))
    }

    private var statusColor: Color {
        switch order.status {
        case .open:
            return .blue
        case .inProgress:
            return .orange
        case .completed:
            return .green
        }
    }
}

#Preview {
    WorkOrderRowView(order: WorkOrder.sampleData()[0])
        .padding()
}
