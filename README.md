# MK BeaconX Tag iOS SDK (Swift)

Swift SDK and example application for **MK BeaconX Tag** Bluetooth beacons.

This repository contains two parts:

| Path | Description |
| --- | --- |
| `MKBeaconXTagApp.xcodeproj` / `MKBeaconXTagApp/` | A ready-to-run, debuggable Xcode example app with the complete feature set: scanning, connection, slot configuration, sensors, static heartbeat, quick switch, settings, device information and DFU |
| `SDK/` | A standalone Swift Package that only contains device communication and protocol parsing, with no business UI. This is the part delivered to customers |

The SDK is a one-to-one Swift port of the original Objective-C module: protocol commands, validation rules, read/write ordering, UI strings, layouts and image assets are preserved. Only the CTMediator / Target routing layer was intentionally left out.

- Repository: <https://github.com/BeaconX-Pro/BXP-Tag-Swift>
- SDK source: `SDK/Sources/MKBeaconXTag`
- Minimum iOS version: iOS 18.0, Xcode 16 or later

## Requirements

| Item | Version |
| --- | --- |
| iOS | 18.0+ |
| Xcode | 16.0+ |
| Swift | 6.0 |

## 1. Run the example app

1. Open `MKBeaconXTagApp.xcodeproj` in Xcode.
2. Select the `MKBeaconXTagApp` scheme and any iOS 18+ device.
3. Bluetooth scanning requires a real device. The app launches on the Simulator, but no beacon can be discovered there.

The example app uses Swift Package Manager. All dependencies are resolved automatically on first open:

| Package | Version |
| --- | --- |
| MKBaseSwiftModule | 1.1.2+ |
| MKSwiftBleModule | 1.1.3+ |
| MKSwiftCustomUI | 1.0.10+ |
| MKSwiftBeaconXCustomUI | 1.0.0+ |
| SnapKit | 5.6.0+ |
| IQKeyboardManagerSwift | 7.0.0+ |

## 2. Add the SDK to your app

The repository exposes the SDK at its root, so the whole repository can be used as a Swift Package dependency directly.

### Option A: Xcode

1. Select **File > Add Package Dependencies…**.
2. Enter the repository URL:

   ```
   https://github.com/BeaconX-Pro/BXP-Tag-Swift.git
   ```

3. Add the **MKBeaconXTag** product to your app target.

### Option B: Package.swift

```swift
dependencies: [
    .package(url: "https://github.com/BeaconX-Pro/BXP-Tag-Swift.git", branch: "main")
],
targets: [
    .target(
        name: "YourApp",
        dependencies: [
            .product(name: "MKBeaconXTag", package: "BXP-Tag-Swift")
        ]
    )
]
```

Pin to a release tag once available:

```swift
.package(url: "https://github.com/BeaconX-Pro/BXP-Tag-Swift.git", from: "1.0.0")
```

The SDK has a single external dependency, which Swift Package Manager resolves for you:

```swift
.package(url: "https://github.com/MOKO-iOS-Base-Library/MKSwiftBleModule.git", from: "1.1.3")
```

### Option C: Source files

Copy `SDK/Sources/MKBeaconXTag` into your project and add `MKSwiftBleModule` through Swift Package Manager as shown above.

### Bluetooth permissions

Add the following keys to your `Info.plist`:

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Your app needs Bluetooth to communicate with the device.</string>
<key>NSBluetoothPeripheralUsageDescription</key>
<string>Your app needs Bluetooth to communicate with the device.</string>
```

## 3. Use the SDK

### 3.1 Scan for devices

```swift
import MKBeaconXTag

MKBXTCentralManager.shared.delegate = self
MKBXTCentralManager.shared.startScan()

func mk_bxt_receiveBeacon(_ beaconList: [MKBXTBaseBeacon]) {
    // Parsed advertising frames of one device
}
```

Supported advertising frame models:

| Model | Description |
| --- | --- |
| `MKBXTiBeacon` | iBeacon frame (UUID, major, minor, Tx power, RSSI@1m) |
| `MKBXTUIDBeacon` | Eddystone UID frame (namespace ID, instance ID) |
| `MKBXTURLBeacon` | Eddystone URL frame |
| `MKBXTTLMBeacon` | Eddystone TLM frame (battery voltage, temperature, advertising count, uptime) |
| `MKBXTTagInfoBeacon` | Device information frame (battery, MAC address, sensor status) |
| `MKBXTProductionTestBeacon` | Production test frame (firmware, MAC address, adv parameters) |

### 3.2 Connect

```swift
// Device protected by a connection password
MKBXTCentralManager.shared.connect(peripheral: peripheral, password: "123456") { peripheral in
    // Connected and authenticated
} failedBlock: { error in
    // Connection or password failure
}

// Device without a connection password
MKBXTCentralManager.shared.connect(peripheral: peripheral) { peripheral in
    // Connected
} failedBlock: { error in
    // Connection failure
}
```

Connection status changes are broadcast through `Notification.Name.mk_bxt_peripheralConnectStateChanged`; the reason of a device-initiated disconnect is delivered with `Notification.Name.mk_bxt_deviceDisconnectType`.

### 3.3 Read data

`MKBXTInterface` provides 25 read APIs, for example:

```swift
MKBXTInterface.bxt_readMacAddress { result in
    let mac = (result as? [String: Any])?["result"] as? [String: Any]
} failedBlock: { error in
}
```

The read APIs cover device information (model, production date, firmware, hardware, software, manufacturer), MAC address, battery voltage, slot parameters, trigger parameters, sensor configuration, static heartbeat, hall sensor, remote reminder, password verification and more. See `MKBXTInterface.swift` for the complete list.

### 3.4 Configure the device

The configuration extension `MKBXTInterface+MKBXTConfig` provides 24 APIs, for example:

```swift
MKBXTInterface.bxt_configConnectable(true) {
    // Configuration succeeded
} failedBlock: { error in
}
```

The configuration APIs cover slot parameters, trigger parameters, device mode, sensor configuration, static heartbeat, hall sensor, remote reminder, LED indicator, power off, factory reset, connection password and more. See `MKBXTInterface+MKBXTConfig.swift` for the complete list.

### 3.5 Notifications

Device state changes are published through `NotificationCenter`:

| Notification | Description |
| --- | --- |
| `.mk_bxt_peripheralConnectStateChanged` | Connection state changed |
| `.mk_bxt_centralManagerStateChanged` | Bluetooth state changed |
| `.mk_bxt_deviceDisconnectType` | Device-initiated disconnection with a reason |
| `.mk_bxt_receiveThreeAxisData` | Live accelerometer data |
| `.mk_bxt_receiveHallSensorStatusChanged` | Live hall sensor status |

### 3.6 DFU

The example app (`Functions/UpdatePage`) demonstrates the complete OTA flow: writing `0x00` to the control characteristic to start the upgrade, sending the firmware in 100-byte chunks, padding the last packet to a 4-byte boundary with `0xFF`, and writing `0x03` to finish. It depends on app-level file pickers and UI, therefore it is not part of the SDK. Reuse `MKBXTDFUModule.swift` from the example app if needed.

## 4. SDK files

| File | Responsibility |
| --- | --- |
| `MKBXTCentralManager.swift` | Global manager: Bluetooth state, scanning, connection, disconnection, password verification |
| `MKBXTInterface.swift` | Device data read APIs (25) |
| `MKBXTInterface+MKBXTConfig.swift` | Device configuration APIs (24) |
| `MKBXTBaseBeacon.swift` | Advertising models (iBeacon, UID, URL, TLM, TagInfo) |
| `MKBXTSDKDataAdopter.swift` | Advertising/response parsing and command building |
| `MKBXTOperation.swift` / `MKBXTTaskAdopter.swift` | Serial task queue, timeout handling and response parsing |
| `MKBXTPeripheral.swift` / `CBPeripheral+MKBXTAdd.swift` | Characteristic read/write wrappers |
| `MKBXTTaskOperationID.swift` | 44 task identifiers |
| `MKBXTSDKDefines.swift` | Protocols, enums and delegate definitions |

## 5. Example app structure

| Path | Description |
| --- | --- |
| `ConnectManager/` | Connection sequence and device capability detection |
| `Functions/ScanPage` | Scanning, filtering and advertising frame parsing |
| `Functions/SlotConfigPage` | Slot and trigger parameter configuration |
| `Functions/SlotPage` | Slot overview |
| `Functions/SensorConfigPage` | Sensor configuration |
| `Functions/AccelerationPage` | Accelerometer configuration |
| `Functions/StaticHeartbeatPage` | Static heartbeat configuration |
| `Functions/HallSensorPage` | Hall sensor configuration |
| `Functions/RemoteReminderPage` | Remote reminder configuration |
| `Functions/QuickSwitchPage` | Quick switches |
| `Functions/SettingPage` | Settings list, password, reset, DFU entry |
| `Functions/DeviceInfoPage` | Device information |
| `Functions/UpdatePage` | DFU file selection and upgrade |
| `Functions/AboutPage` | About page |
| `Functions/TabBarPage` | Main tab bar |
| `Expand/`, `Resources/` | Image helper and PNG assets |

`ConnectManager`, `Functions`, `Expand` and `Resources` belong to the example app and are not delivered as part of the SDK.

## 6. Notes

- Bluetooth scanning, connection, password verification, sensor data and the DFU upgrade must be validated on a real device.
- The SDK validates parameters before sending a command; `nil`/empty required arguments are rejected with an `NSError` whose `userInfo["errorInfo"]` contains a readable reason. All results and errors are delivered on the main thread.
