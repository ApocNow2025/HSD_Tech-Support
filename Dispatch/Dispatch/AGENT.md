# Dispatch App - Agent Notes

## Summary of work done
- Replaced the default CoreData list with a SwiftUI tabbed shell and sectioned views for Service Requests, Van Inventory, Customer Database, My Team, Map My Day, Calendar, and Tech Resources.
- Added in-memory models and sample data for work orders, customers (with JDE #), inventory, team members, and calendar events.
- Built Service Requests list/detail/edit UI with search, filters, and quick actions.
- Added My Team map with sample member locations and a larger, full-width map card.
- Built Calendar view with:
  - Monthly grid
  - Today/Tomorrow sections
  - Focused day view on tap
  - Event day markers and color rules
  - Real-time driving ETA (time & distance) using MapKit
  - "Navigate" button opening Apple Maps
- Added Customer Database search-first UI (no All Customers list), with search by name, JDE #, address, phone.
- Added location permission string to Info.plist build settings.
- Set PRODUCT_MODULE_NAME to avoid Dispatch module name collision.

## Current UI behaviors
- Calendar day colors:
  - Today = blue
  - Past days = no color unless there is an open SR (orange)
  - Future days with events = orange
  - Future days with no events = green
- Calendar events now show calculated driving time and distance instead of just linear distance.
- Calendar events have a "Navigate" button.
- Calendar tap on a day opens a focused day view; "Show All" returns to full list.
- Calendar list scroll updates the selected day highlight in the month grid.
- Calendar title is now a large, leading navigation button that opens a stubbed navigation page.
- Calendar month grid is pulled closer to the top title area by reducing padding.
- Calendar view includes a persistent Home button that switches to the main Requests tab.

## Known limitations / stubs
- NES and Outlook APIs are stubbed with local sample data.
- GPS distance uses live CoreLocation.
- CoreData is still in project but not used in UI logic.

## Next steps (recommended)
1) Data layer
   - Define real NES data model and API integration.
   - Add Outlook events integration (MS Graph) and SSO setup.
   - Implement offline-first storage and sync queue.

2) Calendar
   - Add filters (NES vs Outlook, Open SR only).
   - Add "Call" and "Start Work Order" actions on event cards.

3) Service Requests
   - Add photo capture, notes, and attachments.
   - Add status workflows (open, in progress, completed).
   - Add history per customer.

4) Customer Database
   - Connect customer lookup to NES data (100k+).
   - Add recent history and parts-on-order from NES.

5) Maps
   - Add map preview and navigation for work orders.
   - Use real-time location for routing and distance.

## Files touched (key)
- Dispatch/ContentView.swift
- Dispatch/DispatchApp.swift
- Dispatch/Models/*.swift
- Dispatch/Views/*.swift
- Dispatch/Services/LocationManager.swift
- Dispatch.xcodeproj/project.pbxproj
