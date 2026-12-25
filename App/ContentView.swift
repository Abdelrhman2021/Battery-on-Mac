import SwiftUI

struct ContentView: View {
    @State private var devices: [BatteryDevice] = []
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            devicesTab.tabItem { Label("Devices", systemImage: "battery.100.bolt") }.tag(0)
            setupTab.tabItem { Label("Setup", systemImage: "iphone.and.arrow.forward") }.tag(1)
        }
        .frame(minWidth: 420, minHeight: 480)
        .task { devices = BatteryService.fetchAll() }
    }

    // MARK: - Devices Tab

    private var devicesTab: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "battery.100.bolt").foregroundStyle(.green)
                Text("Battery Widget").font(.headline)
            }.padding(.top, 12)

            VStack(alignment: .leading, spacing: 6) {
                step("1", "Right-click your desktop")
                step("2", "Select \"Edit Widgets...\"")
                step("3", "Search for \"Battery\"")
                step("4", "Drag the widget to your desktop")
            }
            .padding()
            .background(.fill.tertiary, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            Divider()
            Text("Detected Devices").font(.subheadline.weight(.semibold))

            if devices.isEmpty {
                ProgressView().padding()
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(devices) { d in
                        HStack(spacing: 10) {
                            Image(systemName: d.category.sfSymbol)
                                .frame(width: 20)
                                .foregroundStyle(d.batteryLevel != nil ? .primary : .tertiary)
                            Text(d.displayName).font(.system(size: 13))
                            Spacer()
                            if let level = d.batteryLevel {
                                Text("\(level)%")
                                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.green)
                            } else {
                                Text("No data")
                                    .font(.system(size: 12)).foregroundStyle(.tertiary)
                            }
                        }
                    }
                }
            }
            Spacer()
        }
        .padding(20)
    }

    // MARK: - iPhone Setup Tab

    private var setupTab: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Get iPhone & Watch Battery")
                    .font(.title3.weight(.semibold))
                    .padding(.top, 12)

                Text("Apple blocks third-party Mac apps from reading iPhone and Watch battery. To work around this, create a simple Shortcut on each iPhone that syncs its battery level to iCloud.")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)

                GroupBox("On each iPhone — create this Shortcut") {
                    VStack(alignment: .leading, spacing: 8) {
                        step("1", "Open the Shortcuts app")
                        step("2", "Tap + to create a new Shortcut")
                        step("3", "Add action: \"Get Battery Level\"")
                        step("4", "Add action: \"Get Device Details\" → Device Name")
                        step("5", "Add action: \"Text\" and paste the template below")
                        step("6", "Add action: \"Save File\" → save to iCloud Drive/BatteryWidget/devices.json (replace if exists)")
                        step("7", "Name it \"Sync Battery\"")
                    }
                    .padding(.vertical, 4)
                }

                GroupBox("Text template for step 5") {
                    Text("""
                    [{"id":"[Device Name]","name":"[Device Name]","displayName":"[Device Name]","batteryLevel":[Battery Level],"isConnected":true,"isCharging":false,"categoryRaw":"iphone"}]
                    """)
                    .font(.system(size: 11, design: .monospaced))
                    .textSelection(.enabled)
                    .padding(4)
                }

                GroupBox("Automate it") {
                    VStack(alignment: .leading, spacing: 6) {
                        step("1", "Go to Shortcuts → Automation tab")
                        step("2", "Tap + → \"Battery Level\"")
                        step("3", "Set to \"Equals 10%\" and \"Rises Above 10%\"")
                        step("4", "Choose your \"Sync Battery\" shortcut")
                        step("5", "Also add automations for Charger connect/disconnect")
                    }
                    .padding(.vertical, 4)
                }

                Text("Once set up, your iPhone battery will appear in the widget whenever it syncs.")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)

                Spacer()
            }
            .padding(20)
        }
    }

    private func step(_ num: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(num)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 20, height: 20)
                .background(Circle().fill(.blue))
            Text(text).font(.system(size: 13))
        }
    }
}
