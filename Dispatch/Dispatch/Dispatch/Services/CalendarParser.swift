import Foundation
import CoreLocation

class CalendarParser {
    static let shared = CalendarParser()
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd'T'HHmmss'Z'"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }()
    
    /// Parses a raw iCalendar (.ics) string into an array of CalendarEvent objects
    func parseICS(_ rawData: String) -> [CalendarEvent] {
        var events: [CalendarEvent] = []
        let lines = rawData.components(separatedBy: .newlines)
        
        var currentEventData: [String: String] = [:]
        var isInsideEvent = false
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed == "BEGIN:VEVENT" {
                isInsideEvent = true
                currentEventData = [:]
            } else if trimmed == "END:VEVENT" {
                if let event = createEvent(from: currentEventData) {
                    events.append(event)
                }
                isInsideEvent = false
            } else if isInsideEvent {
                let parts = trimmed.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: true)
                if parts.count == 2 {
                    let key = String(parts[0])
                    let value = String(parts[1])
                    currentEventData[key] = value
                }
            }
        }
        
        return events
    }
    
    private func createEvent(from data: [String: String]) -> CalendarEvent? {
        guard let summary = data["SUMMARY"],
              let startStr = data["DTSTART"],
              let startDate = parseDate(startStr) else {
            return nil
        }
        
        let endDate = parseDate(data["DTEND"] ?? "") ?? startDate.addingTimeInterval(3600)
        let location = data["LOCATION"] ?? "No location"
        let description = data["DESCRIPTION"] ?? ""
        let uid = data["UID"] ?? UUID().uuidString
        
        return CalendarEvent(
            id: UUID(uuidString: uid) ?? UUID(),
            title: summary,
            detail: description,
            startDate: startDate,
            endDate: endDate,
            locationName: location,
            address: location,
            coordinate: nil, // Would require geocoding in a real app
            source: .outlook,
            isOpenSR: false,
            workOrderNotes: description
        )
    }
    
    private func parseDate(_ dateStr: String) -> Date? {
        // Handle basic ICS date formats: 20260116T083000Z or 20260116T083000
        let cleanDate = dateStr.replacingOccurrences(of: ";.*", with: "", options: .regularExpression)
        return dateFormatter.date(from: cleanDate) ?? ISO8601DateFormatter().date(from: cleanDate)
    }
}
