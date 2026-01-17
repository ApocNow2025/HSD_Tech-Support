import SwiftUI
import MapKit

struct MapMarkerItem: Identifiable, Hashable {
    let id: UUID
    let event: CalendarEvent
    let coordinate: CLLocationCoordinate2D

    static func == (lhs: MapMarkerItem, rhs: MapMarkerItem) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

struct MapMyDayView: View {
    @StateObject private var locationManager = LocationManager()
    @State private var markers: [MapMarkerItem] = []
    @State private var selectedMarkerID: UUID?
    @State private var position: MapCameraPosition = .automatic
    
    // Stable events list
    private let events = CalendarEvent.stubEvents()

    var body: some View {
        ZStack(alignment: .bottom) {
            Map(position: $position, selection: $selectedMarkerID) {
                UserAnnotation()
                
                ForEach(markers) { marker in
                    Marker(
                        marker.event.customerName ?? marker.event.title,
                        systemImage: markerIcon(for: marker.event),
                        coordinate: marker.coordinate
                    )
                    .tint(markerColor(for: marker.event))
                    .tag(marker.id) // Selection works on ID
                }
            }
            .mapStyle(.standard)
            
            // Detail Card
            if let selectedID = selectedMarkerID,
               let selected = markers.first(where: { $0.id == selectedID }) {
                markerDetailCard(for: selected.event)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding()
                    .padding(.bottom, 20) // Give space for tab bar
            }
        }
        .navigationTitle("Map My Day")
        .task {
            await loadMarkers()
        }
    }

    private func loadMarkers() async {
        var newMarkers: [MapMarkerItem] = []
        
        // Add events that already have coordinates immediately
        for event in events {
            if let coord = event.coordinate {
                newMarkers.append(MapMarkerItem(id: event.id, event: event, coordinate: coord))
            }
        }
        
        // Update with what we have first
        let initialMarkers = newMarkers
        await MainActor.run {
            self.markers = initialMarkers
        }
        
        // Then try geocoding the rest
        for event in events where event.coordinate == nil {
            if !event.address.isEmpty && event.address.lowercased() != "teams" && event.address.lowercased() != "remote" {
                if let coord = await locationManager.geocodeAddress(event.address) {
                    newMarkers.append(MapMarkerItem(id: event.id, event: event, coordinate: coord))
                }
            }
        }
        
        await MainActor.run {
            withAnimation(.spring()) {
                self.markers = newMarkers
            }
        }
    }

    private func markerColor(for event: CalendarEvent) -> Color {
        if event.source == .outlook { return .orange }
        if event.srType == "Installation" { return .green }
        return .blue
    }

    private func markerIcon(for event: CalendarEvent) -> String {
        if event.source == .outlook { return "envelope.fill" }
        if event.srType == "Installation" { return "hammer.fill" }
        return "wrench.and.screwdriver.fill"
    }

    @ViewBuilder
    private func markerDetailCard(for event: CalendarEvent) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(event.customerName ?? event.detail)
                        .font(.headline)
                    if let sr = event.srNumber {
                        Text(sr).font(.caption.monospaced()).foregroundStyle(.blue)
                    }
                }
                Spacer()
                Button { selectedMarkerID = nil } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                        .font(.title2)
                }
            }
            
            Text(event.address)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            HStack {
                Label(event.startDate.formatted(date: .omitted, time: .shortened), systemImage: "clock")
                    .font(.caption.bold())
                Spacer()
                Button {
                    let mapItem = MKMapItem(placemark: MKPlacemark(coordinate: event.coordinate ?? CLLocationCoordinate2D()))
                    mapItem.name = event.customerName ?? event.title
                    mapItem.openInMaps()
                } label: {
                    Label("Navigate", systemImage: "arrow.triangle.turn.up.right.circle.fill")
                        .font(.subheadline.bold())
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .background(Color.white.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(radius: 10)
    }
}

#Preview {
    NavigationStack {
        MapMyDayView()
    }
}
