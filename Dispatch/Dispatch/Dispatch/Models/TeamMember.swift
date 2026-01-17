import CoreLocation
import Foundation

struct TeamMember: Identifiable {
    enum Status: String {
        case active = "Active"
        case offline = "Offline"
        case onSite = "On Site"
    }

    var id: UUID
    var name: String
    var role: String
    var region: String
    var status: Status
    var coordinate: CLLocationCoordinate2D
    
    var initials: String {
        let parts = name.components(separatedBy: " ")
        let first = parts.first?.prefix(1) ?? ""
        let last = parts.count > 1 ? (parts.last?.prefix(1) ?? "") : ""
        return "\(first)\(last)".uppercased()
    }
}

extension TeamMember {
    static func sampleData() -> [TeamMember] {
        [
            TeamMember(
                id: UUID(),
                name: "Alex Moreno",
                role: "Field Tech",
                region: "Bay Area",
                status: .onSite,
                coordinate: CLLocationCoordinate2D(latitude: 37.7891, longitude: -122.4016)
            ),
            TeamMember(
                id: UUID(),
                name: "Dana Park",
                role: "Senior Tech",
                region: "Peninsula",
                status: .active,
                coordinate: CLLocationCoordinate2D(latitude: 37.5630, longitude: -122.3255)
            ),
            TeamMember(
                id: UUID(),
                name: "Sam Patel",
                role: "Ops Manager",
                region: "North Coast",
                status: .active,
                coordinate: CLLocationCoordinate2D(latitude: 38.4405, longitude: -122.7144)
            ),
            TeamMember(
                id: UUID(),
                name: "Chris Jordan",
                role: "Field Tech",
                region: "South Bay",
                status: .offline,
                coordinate: CLLocationCoordinate2D(latitude: 37.3382, longitude: -121.8863)
            )
        ]
    }
}