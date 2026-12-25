import Foundation
import IOKit
import IOKit.ps

final class BatteryService {

    static let iCloudFolder: URL = {
        let home = FileManager.default.homeDirectoryForCurrentUser
        return home
            .appendingPathComponent("Library/Mobile Documents/com~apple~CloudDocs/BatteryWidget")
    }()

    static let appGroupContainer: URL? = {
        FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "GTSBZ9SCZ2.com.abdelrhman.battery-widget"
        )
    }()

    static func fetchAll() -> [BatteryDevice] {
        var devices: [BatteryDevice] = []
        if let mac = macBattery() { devices.append(mac) }

        var bt = bluetoothDevices()
        let remote = iCloudDevices()

        for r in remote {
            if let idx = bt.firstIndex(where: { sameDevice($0, r) }) {
                if bt[idx].batteryLevel == nil && r.batteryLevel != nil {
                    bt[idx].batteryLevel = r.batteryLevel
                    bt[idx].isCharging = r.isCharging
                }
            } else {
                bt.append(r)
            }
        }

        // If we got BT devices, cache them for the widget
        if !bt.isEmpty {
            cacheDevices(bt)
        }

        // If no BT devices (sandbox), try reading cached data
        if bt.isEmpty {
            bt = cachedDevices()
        }

        let order: [DeviceCategory] = [.iphone, .appleWatch, .airpods, .airpodsPro, .airpodsMax, .headphones, .keyboard, .mouse, .trackpad, .other]
        let sorted = bt.sorted { a, b in
            let ai = order.firstIndex(of: a.category) ?? order.count
            let bi = order.firstIndex(of: b.category) ?? order.count
            return ai != bi ? ai < bi : a.name < b.name
        }
        devices.append(contentsOf: sorted)
        return devices
    }

    private static func sameDevice(_ a: BatteryDevice, _ b: BatteryDevice) -> Bool {
        a.category == b.category && a.displayName.lowercased() == b.displayName.lowercased()
    }

    // MARK: - App Groups cache

    static func cacheDevices(_ devices: [BatteryDevice]) {
        guard let container = appGroupContainer else { return }
        let file = container.appendingPathComponent("cached_devices.json")
        try? JSONEncoder().encode(devices).write(to: file)
    }

    static func cachedDevices() -> [BatteryDevice] {
        guard let container = appGroupContainer else { return [] }
        let file = container.appendingPathComponent("cached_devices.json")
        guard let data = try? Data(contentsOf: file),
              let devices = try? JSONDecoder().decode([BatteryDevice].self, from: data) else { return [] }
        return devices
    }

    // MARK: - Mac internal battery

    static func macBattery() -> BatteryDevice? {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let list = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [Any],
              let src = list.first,
              let desc = IOPSGetPowerSourceDescription(info, src as CFTypeRef)?.takeUnretainedValue() as? [String: Any] else { return nil }

        let level = desc["Current Capacity"] as? Int
        let state = desc["Power Source State"] as? String ?? ""
        let isCharging = state == "AC Power" || (desc["Is Charging"] as? Int) == 1

        let hostName = Host.current().localizedName ?? "Mac"
        return BatteryDevice(
            id: "mac-internal",
            name: hostName,
            displayName: hostName,
            batteryLevel: level,
            isConnected: true,
            isCharging: isCharging,
            categoryRaw: DeviceCategory.mac.rawValue
        )
    }

    // MARK: - Bluetooth devices via system_profiler

    static func bluetoothDevices() -> [BatteryDevice] {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/sbin/system_profiler")
        task.arguments = ["SPBluetoothDataType", "-json"]
        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = Pipe()
        do { try task.run(); task.waitUntilExit() } catch { return [] }

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let arr = json["SPBluetoothDataType"] as? [[String: Any]],
              let bt = arr.first else { return [] }

        var devices: [BatteryDevice] = []
        for section in ["device_connected", "device_not_connected"] {
            let connected = section == "device_connected"
            guard let list = bt[section] as? [[String: Any]] else { continue }
            for dict in list {
                for (name, value) in dict {
                    guard let info = value as? [String: Any] else { continue }
                    let cat = categorize(name: name, info: info)
                    if cat == .mac { continue }

                    var level: Int?
                    if let v = info["device_batteryLevelMain"] as? String { level = Int(v) }
                    if level == nil, let l = info["device_batteryLevelLeft"] as? String,
                       let r = info["device_batteryLevelRight"] as? String,
                       let li = Int(l), let ri = Int(r) { level = min(li, ri) }

                    let charging = (info["device_isCharging"] as? String) == "attrib_Yes"
                    let addr = (info["device_address"] as? String) ?? name

                    devices.append(BatteryDevice(
                        id: addr, name: name,
                        displayName: cleanName(name),
                        batteryLevel: level,
                        isConnected: connected,
                        isCharging: charging,
                        categoryRaw: cat.rawValue
                    ))
                }
            }
        }
        return devices
    }

    // MARK: - iCloud synced devices (from iOS Shortcuts)

    static func iCloudDevices() -> [BatteryDevice] {
        let file = iCloudFolder.appendingPathComponent("devices.json")
        guard let data = try? Data(contentsOf: file),
              let arr = try? JSONDecoder().decode([BatteryDevice].self, from: data) else { return [] }
        return arr
    }

    // MARK: - Helpers

    private static func categorize(name: String, info: [String: Any]) -> DeviceCategory {
        let l = name.lowercased()
        let minor = (info["device_minorType"] as? String)?.lowercased() ?? ""
        if l.contains("macbook") || l.contains("imac") || l.contains("mac pro") || l.contains("mac mini") || l.contains("mac studio") { return .mac }
        if l.contains("iphone") { return .iphone }
        if l.contains("apple") && l.contains("watch") { return .appleWatch }
        if l.contains("airpods max") { return .airpodsMax }
        if l.contains("airpods pro") { return .airpodsPro }
        if l.contains("airpods") { return .airpods }
        if l.contains("keyboard") { return .keyboard }
        if l.contains("mouse") { return .mouse }
        if l.contains("trackpad") { return .trackpad }
        if minor.contains("headphone") || minor.contains("headset") { return .headphones }
        return .other
    }

    private static func cleanName(_ name: String) -> String {
        var n = name
            .replacingOccurrences(of: "\u{2019}", with: "'")
            .replacingOccurrences(of: "\u{00a0}", with: " ")
        if let r = n.range(of: "'s ") { n = String(n[r.upperBound...]) }
        return n
    }
}
