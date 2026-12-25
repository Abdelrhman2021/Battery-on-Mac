import SwiftUI
import WidgetKit

// MARK: - Main Widget View

struct BatteryWidgetView: View {
    var entry: BatteryEntry

    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:  smallView
        case .systemMedium: mediumView
        case .systemLarge:  largeView
        default:            mediumView
        }
    }

    // MARK: Small — compact vertical list

    private var smallView: some View {
        VStack(spacing: 0) {
            ForEach(Array(entry.devices.prefix(4).enumerated()), id: \.element.id) { index, device in
                SmallDeviceRow(device: device)
                if index < min(entry.devices.count, 4) - 1 {
                    Divider().padding(.leading, 32)
                }
            }
            if entry.devices.isEmpty { emptyView }
            Spacer(minLength: 0)
        }
    }

    // MARK: Medium — icon grid

    private var mediumView: some View {
        let devices = entry.devices.prefix(4)
        return HStack(spacing: 0) {
            ForEach(Array(devices.enumerated()), id: \.element.id) { index, device in
                DeviceCell(device: device)
                    .frame(maxWidth: .infinity)
                if index < devices.count - 1 {
                    Divider().padding(.vertical, 8)
                }
            }
            if entry.devices.isEmpty { emptyView }
        }
    }

    // MARK: Large — detailed list

    private var largeView: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Battery")
                    .font(.system(size: 15, weight: .semibold))
                Spacer()
            }
            .padding(.bottom, 10)

            ForEach(Array(entry.devices.enumerated()), id: \.element.id) { index, device in
                LargeDeviceRow(device: device)
                if index < entry.devices.count - 1 {
                    Divider().padding(.leading, 44)
                }
            }
            if entry.devices.isEmpty { emptyView }
            Spacer(minLength: 0)
        }
    }

    private var emptyView: some View {
        VStack(spacing: 6) {
            Image(systemName: "battery.0percent")
                .font(.system(size: 28))
                .foregroundStyle(.tertiary)
            Text("No Devices")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Small Widget Row

private struct SmallDeviceRow: View {
    let device: BatteryDevice

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: device.category.sfSymbol)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(device.isConnected ? .primary : .tertiary)
                .frame(width: 20)

            Text(device.displayName)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(device.isConnected ? .primary : .secondary)
                .lineLimit(1)

            Spacer(minLength: 0)

            if let level = device.batteryLevel {
                HStack(spacing: 3) {
                    Image(systemName: batterySymbol(level: level, charging: device.isCharging))
                        .font(.system(size: 12))
                        .foregroundStyle(levelColor(level))
                        .symbolRenderingMode(.hierarchical)
                    Text("\(level)%")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(levelColor(level))
                        .monospacedDigit()
                }
            }
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Medium Widget Cell (vertical icon + label)

private struct DeviceCell: View {
    let device: BatteryDevice

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(.fill.quaternary)
                    .frame(width: 40, height: 40)

                Image(systemName: device.category.sfSymbol)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(device.isConnected ? .primary : .tertiary)
                    .symbolRenderingMode(.hierarchical)
            }

            Text(device.displayName)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(device.isConnected ? .primary : .secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            if let level = device.batteryLevel {
                HStack(spacing: 2) {
                    Image(systemName: batterySymbol(level: level, charging: device.isCharging))
                        .font(.system(size: 11))
                        .foregroundStyle(levelColor(level))
                        .symbolRenderingMode(.hierarchical)
                    Text("\(level)%")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(levelColor(level))
                        .monospacedDigit()
                }
            } else {
                Text("—")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.tertiary)
            }
        }
    }
}

// MARK: - Large Widget Row

private struct LargeDeviceRow: View {
    let device: BatteryDevice

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(.fill.quaternary)
                    .frame(width: 36, height: 36)

                Image(systemName: device.category.sfSymbol)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(device.isConnected ? .primary : .tertiary)
                    .symbolRenderingMode(.hierarchical)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(device.displayName)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(device.isConnected ? .primary : .secondary)
                    .lineLimit(1)

                if !device.isConnected {
                    Text("Not Connected")
                        .font(.system(size: 11))
                        .foregroundStyle(.tertiary)
                }
            }

            Spacer(minLength: 0)

            if let level = device.batteryLevel {
                HStack(spacing: 4) {
                    Image(systemName: batterySymbol(level: level, charging: device.isCharging))
                        .font(.system(size: 14))
                        .foregroundStyle(levelColor(level))
                        .symbolRenderingMode(.hierarchical)
                    Text("\(level)%")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(levelColor(level))
                        .monospacedDigit()
                }
            } else if device.isConnected {
                Text("—")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - SF Symbol Battery

private func batterySymbol(level: Int, charging: Bool) -> String {
    if charging { return "battery.100percent.bolt" }
    switch level {
    case 76...100: return "battery.100percent"
    case 51...75:  return "battery.75percent"
    case 26...50:  return "battery.50percent"
    case 11...25:  return "battery.25percent"
    default:       return "battery.0percent"
    }
}

// MARK: - Colors

private func levelColor(_ level: Int) -> Color {
    if level <= 10 { return .red }
    if level <= 20 { return .orange }
    return .green
}
