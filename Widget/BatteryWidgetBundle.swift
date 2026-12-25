import SwiftUI
import WidgetKit

@main
struct BatteryWidgetBundle: WidgetBundle {
    var body: some Widget {
        BatteryStatusWidget()
    }
}

struct BatteryEntry: TimelineEntry {
    let date: Date
    let devices: [BatteryDevice]
}

struct BatteryProvider: TimelineProvider {
    func placeholder(in context: Context) -> BatteryEntry {
        BatteryEntry(date: .now, devices: Self.placeholderDevices)
    }

    func getSnapshot(in context: Context, completion: @escaping (BatteryEntry) -> Void) {
        if context.isPreview {
            completion(BatteryEntry(date: .now, devices: Self.placeholderDevices))
        } else {
            completion(BatteryEntry(date: .now, devices: BatteryService.fetchAll()))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BatteryEntry>) -> Void) {
        let devices = BatteryService.fetchAll()
        let entry = BatteryEntry(date: .now, devices: devices)
        let next = Calendar.current.date(byAdding: .minute, value: 5, to: .now)!
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private static let placeholderDevices: [BatteryDevice] = [
        BatteryDevice(id: "mac", name: "MacBook Pro", displayName: "MacBook Pro",
                      batteryLevel: 74, isConnected: true, isCharging: false, categoryRaw: "mac"),
        BatteryDevice(id: "iphone", name: "iPhone", displayName: "iPhone",
                      batteryLevel: 62, isConnected: true, isCharging: false, categoryRaw: "iphone"),
        BatteryDevice(id: "watch", name: "Apple Watch", displayName: "Apple Watch",
                      batteryLevel: 88, isConnected: true, isCharging: true, categoryRaw: "appleWatch"),
        BatteryDevice(id: "airpods", name: "AirPods Max", displayName: "AirPods Max",
                      batteryLevel: 45, isConnected: true, isCharging: false, categoryRaw: "airpodsMax"),
    ]
}

struct BatteryStatusWidget: Widget {
    let kind = "BatteryStatusWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BatteryProvider()) { entry in
            BatteryWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Battery")
        .description("Battery levels for your Mac and connected devices.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
