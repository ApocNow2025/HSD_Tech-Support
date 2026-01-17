import SwiftUI
import MapKit

struct MyTeamView: View {
    let team: [TeamMember]
    @State private var selectedMemberID: UUID?
    @State private var position: MapCameraPosition = .automatic
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Full Screen Map
            Map(position: $position, selection: $selectedMemberID) {
                UserAnnotation()
                
                ForEach(team) { member in
                    Annotation(member.name, coordinate: member.coordinate) {
                        teamPin(for: member)
                            .tag(member.id)
                    }
                }
            }
            .mapStyle(.standard)
            .ignoresSafeArea(edges: .bottom)
            .background(Color.clear)
            
            // Adaptive Member Details Card
            if let selectedID = selectedMemberID,
               let member = team.first(where: { $0.id == selectedID }) {
                memberDetailCard(for: member)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding()
                    .padding(.bottom, 60) // Stay above tab bar
            }
        }
        .navigationTitle("My Team")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    withAnimation { position = .automatic }
                } label: {
                    Image(systemName: "scope")
                }
            }
        }
    }

    private func teamPin(for member: TeamMember) -> some View {
        Circle()
            .fill(member.status == .offline ? Color.gray : Color.blue)
            .frame(width: 44, height: 44)
            .overlay(
                Text(member.initials)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
            )
            .shadow(radius: 4)
            .scaleEffect(selectedMemberID == member.id ? 1.2 : 1.0)
            .animation(.spring(), value: selectedMemberID)
            .accessibilityLabel("Team member \(member.name), status \(member.status.rawValue)")
    }

    @ViewBuilder
    private func memberDetailCard(for member: TeamMember) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(member.name)
                        .font(.title3.bold())
                    Text(member.role)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                statusBadge(for: member.status)
            }
            
            Divider()
            
            HStack(spacing: 20) {
                actionButton(title: "Call", icon: "phone.fill", color: .green)
                actionButton(title: "Message", icon: "message.fill", color: .blue)
                actionButton(title: "Route", icon: "arrow.triangle.turn.up.right.fill", color: .primary)
            }
        }
        .padding()
        .background(Color.white.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.15), radius: 10)
    }

    private func statusBadge(for status: TeamMember.Status) -> some View {
        Text(status.rawValue)
            .font(.caption2.bold())
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor(for: status).opacity(0.2))
            .foregroundStyle(statusColor(for: status))
            .clipShape(Capsule())
    }

    private func statusColor(for status: TeamMember.Status) -> Color {
        switch status {
        case .active: return .green
        case .onSite: return .blue
        case .offline: return .gray
        }
    }

    private func actionButton(title: String, icon: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .frame(width: 44, height: 44)
                .background(color.opacity(0.1))
                .clipShape(Circle())
            Text(title)
                .font(.caption2)
        }
        .foregroundStyle(color)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    NavigationStack {
        MyTeamView(team: TeamMember.sampleData())
    }
}