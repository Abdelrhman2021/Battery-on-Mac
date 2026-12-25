# Battery on Mac

A native macOS desktop widget that shows battery levels for all your Apple devices in one place.

![macOS 15+](https://img.shields.io/badge/macOS-15%2B-blue)
![Swift 6](https://img.shields.io/badge/Swift-6-orange)
![License: MIT](https://img.shields.io/badge/License-MIT-green)

## Features

- **Native macOS Widget** — appears in the widget gallery alongside Apple's own widgets
- **Mac Battery** — shows your Mac's battery level and charging status via IOKit
- **Bluetooth Devices** — detects AirPods, AirPods Pro, AirPods Max, keyboards, mice, trackpads, and other Bluetooth devices
- **iPhone & Apple Watch** — syncs battery levels via iCloud using iOS Shortcuts
- **Apple Design** — SF Symbols, clean typography, three widget sizes (small, medium, large)

## Screenshots

| Small | Medium | Large |
|-------|--------|-------|
| Compact list of devices | Icon grid with circular backgrounds | Detailed list with dividers |

## Requirements

- macOS 15.0+
- Xcode 16+
- Apple Developer account (free works for personal use)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

## Build & Install

```bash
# Clone the repo
git clone https://github.com/AHatem/Battery-on-Mac.git
cd Battery-on-Mac

# Generate Xcode project and build
./build.sh
```

Or build manually:

```bash
xcodegen generate

xcodebuild \
    -project BatteryWidget.xcodeproj \
    -scheme BatteryWidget \
    -configuration Release \
    -derivedDataPath build \
    CODE_SIGN_STYLE=Automatic \
    build
```

Then copy `build/Build/Products/Release/Battery Widget.app` to `/Applications/` and launch it.

### Add the Widget

1. Right-click your desktop
2. Select **Edit Widgets...**
3. Search for **Battery**
4. Choose your preferred size (small, medium, or large)

## iPhone & Apple Watch Battery Setup

Apple restricts third-party Mac apps from reading iPhone/Watch battery levels. The workaround is a simple iOS Shortcut that syncs battery data to iCloud:

1. Open **Shortcuts** on your iPhone
2. Create a new shortcut named **"Sync Battery"**
3. Add these actions:
   - **Get Battery Level**
   - **Get Device Details** → Device Name
   - **Text** with this template:
     ```
     [{"id":"[Device Name]","name":"[Device Name]","displayName":"[Device Name]","batteryLevel":[Battery Level],"isConnected":true,"isCharging":false,"categoryRaw":"iphone"}]
     ```
   - **Save File** → iCloud Drive / BatteryWidget / `devices.json` (replace if exists)
4. Automate it: **Shortcuts → Automation → Battery Level** changes or charger connects/disconnects

## Architecture

```
Battery on Mac/
├── App/                    # Main app (setup instructions UI)
│   ├── BatteryWidgetApp.swift
│   ├── ContentView.swift
│   └── BatteryWidget.entitlements
├── Widget/                 # WidgetKit extension
│   ├── BatteryWidgetBundle.swift
│   ├── BatteryViews.swift
│   ├── BatteryWidgetExtension.entitlements
│   └── Info.plist
├── Shared/                 # Shared code between app and widget
│   ├── BatteryDevice.swift
│   └── BatteryService.swift
├── project.yml             # XcodeGen spec
└── build.sh
```

**Data sources:**
- **Mac battery**: `IOPSCopyPowerSourcesInfo` (IOKit)
- **Bluetooth devices**: `system_profiler SPBluetoothDataType` (via main app, cached to App Groups)
- **iPhone/Watch**: iCloud Drive JSON file (written by iOS Shortcuts)

## Contributing

Contributions are welcome! Some ideas:

- [ ] Auto-detect widget refresh interval based on battery changes
- [ ] Support for multiple iPhones in the Shortcut template
- [ ] Configurable widget (choose which devices to show)
- [ ] Menu bar icon with quick battery overview
- [ ] Battery history/graphs
- [ ] Notifications for low battery on any device

1. Fork the repo
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

MIT License — see [LICENSE](LICENSE) for details.
