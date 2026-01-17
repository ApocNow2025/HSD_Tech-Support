import CoreLocation
import Foundation

struct CalendarEvent: Identifiable {
    enum Source: String {
        case nes = "NES"
        case outlook = "Outlook"
    }

    var id: UUID
    var title: String
    var detail: String
    var startDate: Date
    var endDate: Date
    var locationName: String
    var address: String
    var coordinate: CLLocationCoordinate2D?
    var source: Source
    var isOpenSR: Bool
    
    // New fields for NES provided events
    var srNumber: String? // e.g. SR26011500043
    var customerName: String?
    var srType: String? // Service, Installation
    var srSubCategory: String? // Regular service, Job check, Preventive MX
    var equipmentCategory: String?
    var workOrderNotes: String?
}

extension CalendarEvent {
    static func fromICS(_ rawICS: String) -> [CalendarEvent] {
        return CalendarParser.shared.parseICS(rawICS)
    }

    static func stubEvents() -> [CalendarEvent] {
        let now = Date()
        let calendar = Calendar.current
        
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) ?? now
        let nextWeek = calendar.date(byAdding: .day, value: 7, to: now) ?? now

        return [
            CalendarEvent(
                id: UUID(),
                title: "SR: Compressor pressure drop",
                detail: "Bright Smile Lab",
                startDate: calendar.date(bySettingHour: 8, minute: 30, second: 0, of: now) ?? now,
                endDate: calendar.date(bySettingHour: 10, minute: 30, second: 0, of: now) ?? now,
                locationName: "Bright Smile Lab",
                address: "1200 Market St, San Francisco, CA",
                coordinate: CLLocationCoordinate2D(latitude: 37.7891, longitude: -122.4016),
                source: .nes,
                isOpenSR: true,
                srNumber: "SR26011500043",
                customerName: "Bright Smile Lab",
                srType: "Service",
                srSubCategory: "Regular service",
                equipmentCategory: "Air Compressor",
                workOrderNotes: "Pressure falls after 20 minutes of operation. Possible leak in the secondary tank or valve failure."
            ),
            CalendarEvent(
                id: UUID(),
                title: "SR: New Operatory Install",
                detail: "City Dental Group",
                startDate: calendar.date(bySettingHour: 9, minute: 0, second: 0, of: tomorrow) ?? tomorrow,
                endDate: calendar.date(bySettingHour: 17, minute: 0, second: 0, of: tomorrow) ?? tomorrow,
                locationName: "City Dental Group",
                address: "450 Sutter St, San Francisco, CA",
                coordinate: CLLocationCoordinate2D(latitude: 37.7895, longitude: -122.4086),
                source: .nes,
                isOpenSR: true,
                srNumber: "SR2601160088",
                customerName: "City Dental Group",
                srType: "Installation",
                srSubCategory: "Full Install",
                equipmentCategory: "Dental Chair & Delivery Unit",
                workOrderNotes: "New operatory room #4. Plumbing and electrical pre-checked. Team install with Mike."
            ),
            CalendarEvent(
                id: UUID(),
                title: "SR: X-Ray Sensor Installation",
                detail: "Ocean View Ortho",
                startDate: calendar.date(bySettingHour: 14, minute: 0, second: 0, of: now) ?? now,
                endDate: calendar.date(bySettingHour: 15, minute: 30, second: 0, of: now) ?? now,
                locationName: "Ocean View Ortho",
                address: "1550 Taraval St, San Francisco, CA",
                coordinate: CLLocationCoordinate2D(latitude: 37.7429, longitude: -122.4834),
                source: .nes,
                isOpenSR: true,
                srNumber: "SR2601150099",
                customerName: "Ocean View Ortho",
                srType: "Installation",
                srSubCategory: "Equipment Add",
                equipmentCategory: "Digital Sensor",
                workOrderNotes: "Install new DEXIS sensor on room 2. Test software integration with Eaglesoft."
            ),
            CalendarEvent(
                id: UUID(),
                title: "Ops Sync",
                detail: "Weekly team check-in",
                startDate: calendar.date(bySettingHour: 13, minute: 0, second: 0, of: now) ?? now,
                endDate: calendar.date(bySettingHour: 14, minute: 0, second: 0, of: now) ?? now,
                locationName: "Remote",
                address: "Teams",
                coordinate: nil,
                source: .outlook,
                isOpenSR: false
            ),
            CalendarEvent(
                id: UUID(),
                title: "SR: Sterilization Center Refresh",
                detail: "Bay Area Smiles",
                startDate: calendar.date(bySettingHour: 8, minute: 0, second: 0, of: nextWeek) ?? nextWeek,
                endDate: calendar.date(bySettingHour: 16, minute: 0, second: 0, of: nextWeek) ?? nextWeek,
                locationName: "Bay Area Smiles",
                address: "2200 O'Farrell St, San Francisco, CA",
                coordinate: CLLocationCoordinate2D(latitude: 37.7831, longitude: -122.4412),
                source: .nes,
                isOpenSR: true,
                srNumber: "SR2601230042",
                customerName: "Bay Area Smiles",
                srType: "Installation",
                srSubCategory: "Cabinetry & Equipment",
                equipmentCategory: "Sterilization Center",
                workOrderNotes: "Full demo of old cabinets and install of new A-dec Sterilization Center. Requires coordinating with electrician for dedicated circuit."
            )
        ]
    }
}
