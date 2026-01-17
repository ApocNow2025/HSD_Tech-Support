import CoreLocation
import MapKit
import SwiftUI

// MARK: - Stable Models
struct DayGroup: Identifiable {
    let id: String // "YYYY-MM-DD"
    let date: Date
    let events: [CalendarEvent]
}

struct CalendarView: View {
    @Binding var selectedTab: AppTab
    @StateObject private var locationManager = LocationManager()
    
    // State
    @State private var events: [CalendarEvent] = CalendarEvent.stubEvents()
    @State private var selectedDate = Date()
    @State private var isDayFocused = false
    @State private var filter: EventFilter = .all
    @AppStorage("calendar_is_collapsed") private var isCollapsed = false
    
    // Sheets
    @State private var showingAddEvent = false
    @State private var eventToEdit: CalendarEvent?
    @State private var showingMonthPicker = false

    enum EventFilter: String, CaseIterable {
        case all = "All"
        case service = "Service"
        case install = "Install"
        case outlook = "Outlook"
    }

    // MARK: - Computed Data
    private var filteredEvents: [CalendarEvent] {
        let base = isDayFocused ? 
            events.filter { Calendar.current.isDate($0.startDate, inSameDayAs: selectedDate) } : events
        
        let sorted = base.sorted { $0.startDate < $1.startDate }
        switch filter {
        case .all: return sorted
        case .service: return sorted.filter { $0.source == .nes && $0.srType == "Service" }
        case .install: return sorted.filter { $0.source == .nes && $0.srType == "Installation" }
        case .outlook: return sorted.filter { $0.source == .outlook }
        }
    }

    private var dayGroups: [DayGroup] {
        let grouped = Dictionary(grouping: filteredEvents) { Calendar.current.startOfDay(for: $0.startDate) }
        let sortedKeys = grouped.keys.sorted()
        return sortedKeys.map { date in
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            return DayGroup(id: formatter.string(from: date), date: date, events: grouped[date] ?? [])
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            filterBar
            
            ScrollView {
                LazyVStack(spacing: 16, pinnedViews: [.sectionHeaders]) {
                    
                    // Calendar Section
                    Section {
                        if !isCollapsed {
                            MonthCalendarView(
                                selectedDate: $selectedDate,
                                eventDays: Set(events.map { Calendar.current.startOfDay(for: $0.startDate) }),
                                openSRDays: Set(events.filter { $0.source == .nes && $0.isOpenSR }.map { Calendar.current.startOfDay(for: $0.startDate) }),
                                onSelectDate: { date in
                                    withAnimation {
                                        selectedDate = date
                                        isDayFocused = true
                                    }
                                },
                                onJumpToDate: { showingMonthPicker = true }
                            )
                            .padding(.top, 10)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    } header: {
                        calendarHeader
                    }
                    
                    // Events Section
                    if dayGroups.isEmpty {
                        ContentUnavailableView("No Events", systemImage: "calendar.badge.exclamationmark", description: Text("Nothing scheduled."))
                            .padding(.top, 40)
                    } else {
                        ForEach(dayGroups) { group in
                            Section {
                                VStack(spacing: 8) {
                                    ForEach(group.events) { event in
                                        CalendarEventRowView(
                                            event: event,
                                            location: locationManager.location,
                                            onDelete: { deleteEvent(event) },
                                            onEdit: { eventToEdit = event }
                                        )
                                    }
                                }
                                .padding(.horizontal)
                            } header: {
                                sectionHeader(for: group.date)
                            }
                        }
                    }
                }
                .padding(.bottom, 30)
            }
            .background(Color.clear)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Today") {
                    withAnimation(.spring()) {
                        selectedDate = Date()
                        isDayFocused = true
                    }
                }
            }
            ToolbarItem(placement: .principal) {
                Button(action: { showingMonthPicker = true }) {
                    HStack(spacing: 4) {
                        Text(selectedDate.formatted(.dateTime.month(.wide).year())).font(.headline)
                        Image(systemName: "chevron.down.circle.fill").font(.caption2).foregroundStyle(.secondary)
                    }
                    .foregroundStyle(.primary)
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack(spacing: 12) {
                    Button { showingAddEvent = true } label: { Image(systemName: "plus").font(.headline) }
                    Button { selectedTab = .requests } label: { Image(systemName: "house").font(.headline) }
                }
            }
        }
        .sheet(isPresented: $showingAddEvent) {
            EventEditSheet(onSave: { events.append($0) })
        }
        .sheet(item: $eventToEdit) { event in
            EventEditSheet(event: event, onSave: { updated in
                if let i = events.firstIndex(where: { $0.id == updated.id }) { events[i] = updated }
            })
        }
        .sheet(isPresented: $showingMonthPicker) {
            MonthPickerSheet(selectedDate: $selectedDate)
        }
    }

    private var filterBar: some View {
        HStack {
            Picker("Filter", selection: $filter) {
                ForEach(EventFilter.allCases, id: \.self) { Text($0.rawValue) }
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 300)
            Spacer()
        }
        .padding(.horizontal).padding(.vertical, 8)
        .background(Color.white.opacity(0.1))
    }

    private var calendarHeader: some View {
        HStack {
            Text("Calendar").font(.subheadline.bold()).foregroundStyle(.white)
            Spacer()
            Button { withAnimation(.spring()) { isCollapsed.toggle() } } label: {
                Image(systemName: isCollapsed ? "calendar.badge.plus" : "calendar.badge.minus").font(.title3)
            }
        }
        .padding(.horizontal).padding(.vertical, 8)
        .background(Color.white.opacity(0.1))
    }

    private func sectionHeader(for date: Date) -> some View {
        HStack {
            Text(dayTitle(for: date)).font(.subheadline.bold()).foregroundStyle(.white)
            Spacer()
            if isDayFocused {
                Button("Show All") { withAnimation { isDayFocused = false } }
                    .font(.caption.bold())
            }
        }
        .padding(.horizontal).padding(.vertical, 8)
        .background(Color.white.opacity(0.05))
    }

    private func deleteEvent(_ event: CalendarEvent) {
        withAnimation { events.removeAll { $0.id == event.id } }
    }

    private func dayTitle(for date: Date) -> String {
        if Calendar.current.isDateInToday(date) { return "Today" }
        if Calendar.current.isDateInTomorrow(date) { return "Tomorrow" }
        return date.formatted(.dateTime.weekday(.wide).month().day())
    }
}

// MARK: - Subviews

private struct MonthCalendarView: View {
    @Binding var selectedDate: Date
    let eventDays: Set<Date>
    let openSRDays: Set<Date>
    let onSelectDate: (Date) -> Void
    let onJumpToDate: () -> Void
    private let calendar = Calendar.current

    var body: some View {
        VStack(spacing: 16) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 12) {
                ForEach(calendar.shortWeekdaySymbols, id: \.self) { symbol in
                    Text(symbol).font(.caption2.bold()).foregroundStyle(.white.opacity(0.8))
                }
                
                let monthDays = days
                ForEach(0..<monthDays.count, id: \.self) { index in
                    if let day = monthDays[index] {
                        dayCell(for: day)
                    } else {
                        Color.clear.frame(width: 36, height: 46)
                    }
                }
            }
            .padding(.horizontal, 12)
        }
        .padding(.bottom, 10)
        .background(Color.clear)
    }

    private func dayCell(for day: Date) -> some View {
        let isSelected = calendar.isDate(day, inSameDayAs: selectedDate)
        let isToday = calendar.isDateInToday(day)
        let dayKey = calendar.startOfDay(for: day)
        let hasEvent = eventDays.contains(dayKey)
        let isFuture = dayKey > calendar.startOfDay(for: Date())
        let weekday = calendar.component(.weekday, from: day)
        let isWeekend = weekday == 1 || weekday == 7

        return VStack(spacing: 6) {
            Text("\(calendar.component(.day, from: day))")
                .font(.system(size: 16, weight: isSelected || isToday ? .bold : .medium))
                .frame(width: 36, height: 36)
                .background(dayColor(isToday: isToday, isSelected: isSelected, hasEvent: hasEvent, isFuture: isFuture, isWeekend: isWeekend))
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.primary.opacity(isSelected ? 0.3 : 0), lineWidth: 1))
            
            if hasEvent {
                Circle().fill(openSRDays.contains(dayKey) ? Color.orange : Color.blue).frame(width: 4, height: 4)
            } else {
                Spacer().frame(height: 4)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { onSelectDate(day) }
    }
    
    private func dayColor(isToday: Bool, isSelected: Bool, hasEvent: Bool, isFuture: Bool, isWeekend: Bool) -> Color {
        if isToday || isSelected { return Color.blue.opacity(0.2) }
        if hasEvent { return Color.orange.opacity(0.25) }
        if isWeekend { return Color.secondary.opacity(0.08) }
        if isFuture { return Color.green.opacity(0.15) }
        return Color.clear
    }

    private var days: [Date?] {
        guard let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: selectedDate)),
              let range = calendar.range(of: .day, in: .month, for: monthStart) else { return [] }
        let offset = (calendar.component(.weekday, from: monthStart) - calendar.firstWeekday + 7) % 7
        return Array(repeating: nil, count: offset) + range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: monthStart) }
    }
}

private struct CalendarEventRowView: View {
    let event: CalendarEvent
    let location: CLLocation?
    let onDelete: () -> Void
    let onEdit: () -> Void
    @State private var travelTime: TimeInterval?
    @State private var routeDistance: CLLocationDistance?
    @State private var isLoadingETA = false
    @State private var showingDetails = false

    var body: some View {
        HStack(spacing: 0) {
            Rectangle().fill(event.source == .nes ? Color.blue : Color.orange).frame(width: 4)
            VStack(alignment: .leading, spacing: 12) {
                content.onTapGesture { showingDetails = true }
                if event.coordinate != nil { etaView }
            }
            .padding(.leading, 12).padding(.vertical, 10)
        }
        .background(Color.white.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.primary.opacity(0.05), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 2)
        .contextMenu {
            Button(action: onEdit) { Label("Edit", systemImage: "pencil") }
            Button(role: .destructive, action: onDelete) { Label("Delete", systemImage: "trash") }
        }
        .sheet(isPresented: $showingDetails) { EventDetailSheet(event: event) }
        .task(id: location) { await calculateRoute() }
    }

    @ViewBuilder
    private var content: some View {
        if event.source == .nes {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(event.customerName ?? event.detail).font(.subheadline.bold())
                        if let sr = event.srNumber { Text(sr).font(.system(size: 10, weight: .medium, design: .monospaced)).foregroundStyle(.blue) }
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(event.startDate.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())).font(.caption.bold())
                        Text("\(event.startDate.formatted(date: .omitted, time: .shortened)) - \(event.endDate.formatted(date: .omitted, time: .shortened))")
                            .font(.system(size: 10, weight: .bold))
                    }.foregroundStyle(.secondary)
                }
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(event.address).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                        Text(event.equipmentCategory ?? "General").font(.system(size: 10, weight: .bold)).padding(.horizontal, 6).padding(.vertical, 2).background(Color.blue.opacity(0.1)).cornerRadius(4)
                    }
                    Spacer()
                    if event.coordinate != nil {
                        Button(action: openMaps) { Image(systemName: "arrow.triangle.turn.up.right.circle.fill").font(.title3).foregroundStyle(.blue) }
                    }
                }
            }
        } else {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Text(event.startDate.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
                        Text("•")
                        Text("\(event.startDate.formatted(date: .omitted, time: .shortened)) - \(event.endDate.formatted(date: .omitted, time: .shortened))")
                    }
                    .font(.caption2.bold())
                    .foregroundStyle(.orange)
                    
                    Text(event.title).font(.subheadline.bold())
                    Text(event.detail).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                }
                Spacer()
                Image(systemName: "envelope.fill").font(.caption).foregroundStyle(.orange.opacity(0.6))
            }
        }
    }

    private var etaView: some View {
        HStack(spacing: 6) {
            if isLoadingETA { ProgressView().controlSize(.mini) }
            else if let t = travelTime, let d = routeDistance { Label("\(String(format: "%.1f mi", d/1609.34)) • \(formatTime(t))", systemImage: "car.fill") }
            else { Label(distanceText, systemImage: "location.fill") }
        }
        .font(.caption2.weight(.medium)).foregroundStyle(.secondary)
        .padding(.horizontal, 10).padding(.vertical, 4).background(Color.secondary.opacity(0.08)).clipShape(Capsule())
    }

    private var distanceText: String {
        guard let loc = location, let coord = event.coordinate else { return "-- mi" }
        return String(format: "%.1f mi", CLLocation(latitude: coord.latitude, longitude: coord.longitude).distance(from: loc) / 1609.34)
    }

    private func formatTime(_ t: TimeInterval) -> String {
        let f = DateComponentsFormatter(); f.allowedUnits = [.hour, .minute]; f.unitsStyle = .abbreviated
        return f.string(from: t) ?? ""
    }

    private func calculateRoute() async {
        guard let loc = location, let dest = event.coordinate, travelTime == nil else { return }
        isLoadingETA = true; defer { isLoadingETA = false }
        let req = MKDirections.Request()
        req.source = MKMapItem(placemark: MKPlacemark(coordinate: loc.coordinate))
        req.destination = MKMapItem(placemark: MKPlacemark(coordinate: dest))
        if let r = try? await MKDirections(request: req).calculate().routes.first {
            travelTime = r.expectedTravelTime; routeDistance = r.distance
        }
    }

    private func openMaps() {
        guard let coord = event.coordinate else { return }
        let item = MKMapItem(placemark: MKPlacemark(coordinate: coord))
        item.name = event.customerName ?? event.title
        item.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
    }
}

// MARK: - Sheets

private struct EventEditSheet: View {
    var event: CalendarEvent?
    var onSave: (CalendarEvent) -> Void
    @Environment(\.dismiss) var dismiss
    @State private var title: String = ""
    @State private var start = Date()
    @State private var end = Date().addingTimeInterval(3600)
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Title", text: $title)
                DatePicker("Start", selection: $start)
                DatePicker("End", selection: $end)
                Section("Notes") { TextEditor(text: $notes).frame(height: 100) }
            }
            .navigationTitle(event == nil ? "New Event" : "Edit")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(CalendarEvent(id: event?.id ?? UUID(), title: title, detail: notes, startDate: start, endDate: end, locationName: "Custom", address: "", coordinate: nil, source: .outlook, isOpenSR: false, workOrderNotes: notes))
                        dismiss()
                    }
                }
            }
            .onAppear { if let e = event { title = e.title; start = e.startDate; end = e.endDate; notes = e.workOrderNotes ?? "" } }
        }
    }
}

private struct MonthPickerSheet: View {
    @Binding var selectedDate: Date
    @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationStack {
            DatePicker("Select", selection: $selectedDate, displayedComponents: .date).datePickerStyle(.graphical).padding()
                .navigationTitle("Jump to Date").navigationBarTitleDisplayMode(.inline)
                .toolbar { Button("Done") { dismiss() } }
        }.presentationDetents([.medium])
    }
}

private struct EventDetailSheet: View {
    let event: CalendarEvent
    @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationStack {
            List {
                Section {
                    if let sr = event.srNumber { LabeledContent("SR#", value: sr) }
                    LabeledContent("Customer", value: event.customerName ?? event.detail)
                    LabeledContent("Time", value: "\(event.startDate.formatted(date: .omitted, time: .shortened)) - \(event.endDate.formatted(date: .omitted, time: .shortened))")
                    LabeledContent("Address", value: event.address)
                } header: { Text("Work Order Details") }
                Section("Notes") { Text(event.workOrderNotes ?? "No notes") }
            }
            .navigationTitle("Service Details").toolbar { Button("Done") { dismiss() } }
        }
    }
}

#Preview {
    NavigationStack {
        CalendarView(selectedTab: .constant(.calendar))
    }
}