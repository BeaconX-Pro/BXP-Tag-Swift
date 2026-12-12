# MK Tag iOS SDK（Swift）

本仓库包含两个部分：

| 目录 | 说明 |
| --- | --- |
| `MKBeaconXTagApp.xcodeproj` / `MKBeaconXTagApp/` | 可直接运行、可调试的 Xcode 示例工程，包含扫描、连接、SLOT 配置、传感器、设置、DFU 等全部功能页面 |
| `SDK/` | 独立可交付给客户的 Swift Package，只包含设备通信与协议解析，不含任何业务 UI |

## 一、运行示例工程

1. 用 Xcode 打开 `MKBeaconXTagApp.xcodeproj`；
2. 选择 `MKBeaconXTagApp` scheme 和任意 iOS 18+ 真机；
3. 蓝牙扫描需要真机，模拟器可正常启动但搜不到设备。

工程使用 Swift Package Manager 依赖以下基础库，首次打开会自动拉取：

- MKBaseSwiftModule 1.1.2+
- MKSwiftBleModule 1.1.3+
- MKSwiftCustomUI 1.0.10+
- MKSwiftBeaconXCustomUI 1.0.0+
- SnapKit 5.6.0+
- IQKeyboardManagerSwift 7.0.0+（键盘避让与点击空白收起）

## 二、SDK 接入（客户）

SDK 源码位于 `SDK/Sources/MKBeaconXTag`，运行环境 iOS 18+、Xcode 16+。

### 方式 1：Swift Package Manager（推荐）

把 `SDK` 目录作为本地 package 加入客户工程：

```swift
.package(path: "../SDK")
```

或把 `SDK` 目录推送到客户可访问的 Git 仓库后：

```swift
.package(url: "https://your-git-host/MKBeaconXTag.git", from: "1.0.0")
```

SDK 只依赖一个基础库，客户工程需同时加入：

```swift
.package(url: "https://github.com/MOKO-iOS-Base-Library/MKSwiftBleModule.git", from: "1.1.3")
```

### 方式 2：源码方式

把 `SDK/Sources/MKBeaconXTag` 整个目录拖入客户工程 target，并同样通过 SPM 引入 `MKSwiftBleModule`。

### Info.plist 权限

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>需要蓝牙与设备通信</string>
<key>NSBluetoothPeripheralUsageDescription</key>
<string>需要蓝牙与设备通信</string>
```

## 三、SDK 使用流程

### 1. 扫描

```swift
import MKBeaconXTag

MKBXTCentralManager.shared.delegate = self

func mk_bxt_receiveBeacon(_ beaconList: [MKBXTBaseBeacon]) {
    // beaconList 为已解析的广播数据
}
```

### 2. 连接

设备广播中带有是否需要密码的标记：

```swift
// 需要密码
MKBXTCentralManager.shared.connect(peripheral: peripheral, password: "123456") { peripheral in
    // 连接成功
} failedBlock: { error in
    // 连接失败
}

// 不需要密码
MKBXTCentralManager.shared.connect(peripheral: peripheral) { peripheral in
    // 连接成功
} failedBlock: { error in
    // 连接失败
}
```

### 3. 读取数据

`MKBXTInterface` 提供 25 个读取接口，例如：

```swift
MKBXTInterface.bxt_readMacAddress { result in
    // result 为设备回传的数据
} failedBlock: { error in
}
```

### 4. 配置设备

`MKBXTInterface+MKBXTConfig` 提供 24 个配置接口，例如：

```swift
MKBXTInterface.bxt_configConnectable(true) {
    // 配置成功
} failedBlock: { error in
}
```

### 5. DFU 升级

示例工程 `Functions/UpdatePage` 演示了完整的 OTA 流程：控制特征写 `0x00` 开启升级、按 100 字节分片写入 OTA Data 特征、末包按 4 字节对齐补 `0xFF`、完成后写 `0x03` 结束。该逻辑依赖 App 层文件选择与进度展示，因此不在 SDK 内，可按 `MKBXTDFUModule.swift` 复用。

## 四、SDK 目录说明

| 文件 | 职责 |
| --- | --- |
| `MKBXTCentralManager.swift` | 全局管理中心：蓝牙状态、扫描、连接、断开 |
| `MKBXTInterface.swift` | 设备数据读取接口（25 个） |
| `MKBXTInterface+MKBXTConfig.swift` | 设备配置接口（24 个） |
| `MKBXTBaseBeacon.swift` | 广播数据模型（UID/URL/TLM/TagInfo/iBeacon 等） |
| `MKBXTSDKDataAdopter.swift` | 广播与回包数据解析 |
| `MKBXTOperation.swift` / `MKBXTTaskAdopter.swift` | 串行任务与超时控制 |
| `MKBXTPeripheral.swift` / `CBPeripheral+MKBXTAdd.swift` | 特征读写封装 |
| `MKBXTTaskOperationID.swift` | 45 个任务 ID |
| `MKBXTSDKDefines.swift` | 通知名、服务与特征 UUID、常量 |

`ConnectManager`、`Functions`、`Expand`、`Resources` 属于示例 App，不随 SDK 交付。
