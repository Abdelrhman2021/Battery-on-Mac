import Foundation

struct BatteryDevice: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var displayName: String
    var batteryLevel: Int?
    var isConnected: Bool
    var isCharging: Bool
    var categoryRaw: String

    var category: DeviceCategory { DeviceCategory(rawValue: categoryRaw) ?? .other }
}

enum DeviceCategory: String, Codable {
    case mac, iphone, appleWatch, airpods, airpodsPro, airpodsMax
    case keyboard, mouse, trackpad, headphones, other

    var sfSymbol: String {
        switch self {
        case .mac:          return "laptopcomputer"
        case .iphone:       return "iphone"
        case .appleWatch:   return "applewatch"
        case .airpods:      return "airpods"
        case .airpodsPro:   return "airpodspro"
        case .airpodsMax:   return "airpodsmax"
        case .keyboard:     return "keyboard.fill"
        case .mouse:        return "magicmouse.fill"
        case .trackpad:     return "trackpad.fill"
        case .headphones:   return "headphones"
        case .other:        return "wave.3.right.circle.fill"
        }
    }
}
