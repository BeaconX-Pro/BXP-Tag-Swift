import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBleModule

public extension Notification.Name {
    nonisolated static let mk_bxt_peripheralConnectStateChanged = Notification.Name("mk_bxt_peripheralConnectStateChangedNotification")
    nonisolated static let mk_bxt_centralManagerStateChanged = Notification.Name("mk_bxt_centralManagerStateChangedNotification")
    nonisolated static let mk_bxt_deviceDisconnectType = Notification.Name("mk_bxt_deviceDisconnectTypeNotification")
    nonisolated static let mk_bxt_receiveThreeAxisData = Notification.Name("mk_bxt_receiveThreeAxisDataNotification")
    nonisolated static let mk_bxt_receiveHallSensorStatusChanged = Notification.Name("mk_bxt_receiveHallSensorStatusChangedNotification")
}

public final class MKBXTCentralManager: NSObject, @unchecked Sendable {
    private nonisolated(unsafe) static var _shared: MKBXTCentralManager?
    private static let sharedLock = NSLock()

    public static var shared: MKBXTCentralManager {
        sharedLock.lock()
        defer { sharedLock.unlock() }
        if let manager = _shared { return manager }
        let manager = MKBXTCentralManager()
        _shared = manager
        return manager
    }

    public static func sharedDealloc() {
        MKSwiftBleBaseCentralManager.singleDealloc()
        sharedLock.lock()
        defer { sharedLock.unlock() }
        _shared = nil
    }

    public static func removeFromCentralList() {
        MKSwiftBleBaseCentralManager.shared.removeCentralManager()
        sharedLock.lock()
        defer { sharedLock.unlock() }
        _shared = nil
    }

    public weak var delegate: MKBXTCentralManagerScanDelegate?
    public private(set) var connectStatus: MKBXTCentralConnectStatus = .unknown

    private var sucBlock: ((CBPeripheral) -> Void)?
    private var failedBlock: ((Error) -> Void)?
    private var needPasswordBlock: (([String: Any]) -> Void)?
    private var password = ""
    private var readingNeedPassword = false
    private var characteristicWriteBlock: ((CBPeripheral, CBCharacteristic, Error?) -> Void)?

    private override init() {
        super.init()
        MKSwiftBleBaseCentralManager.shared.configCentralManager(self)
    }

    public func centralManager() -> CBCentralManager {
        MKSwiftBleBaseCentralManager.shared.centralManager
    }

    public func peripheral() -> CBPeripheral? {
        MKSwiftBleBaseCentralManager.shared.peripheral()
    }

    public func centralStatus() -> MKBXTCentralManagerStatus {
        MKSwiftBleBaseCentralManager.shared.centralStatus == .enable ? .enable : .unable
    }

    public func otaContralCharacteristic() -> CBCharacteristic? {
        guard connectStatus == .connected, let peripheral = peripheral() else { return nil }
        return peripheral.bxt_otaControl
    }

    public func otaDataCharacteristic() -> CBCharacteristic? {
        guard connectStatus == .connected, let peripheral = peripheral() else { return nil }
        return peripheral.bxt_otaData
    }

    public func startScan() {
        MKSwiftBleBaseCentralManager.shared.scanForPeripherals(withServices: [
            CBUUID(string: "FEAA"),
            CBUUID(string: "FEAB"),
            CBUUID(string: "EA01"),
            CBUUID(string: "EB01")
        ], options: nil)
    }

    public func stopScan() {
        MKSwiftBleBaseCentralManager.shared.stopScan()
    }

    public func readNeedPassword(peripheral: CBPeripheral,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping @Sendable (Error) -> Void) {
        if readingNeedPassword {
            operationFailedBlock(message: "Device is busy now", failedBlock: failedBlock)
            return
        }
        readingNeedPassword = true
        needPasswordBlock = nil
        self.failedBlock = nil
        self.failedBlock = failedBlock

        needPasswordBlock = { [weak self] result in
            guard let self else { return }
            guard MKValidator.isValidDictionary(result) else {
                self.clearAllParams()
                self.operationFailedBlock(message: "Read Error", failedBlock: failedBlock)
                return
            }
            self.clearAllParams()
            self.runOnMain {
                sucBlock(result)
            }
        }

        let bxtPeripheral = MKBXTPeripheral(peripheral: peripheral)
        Task { @MainActor in
            do {
                _ = try await MKSwiftBleBaseCentralManager.shared.connectDevice(bxtPeripheral)
                self.confirmNeedPassword()
            } catch {
                self.clearAllParams()
                failedBlock(error)
            }
        }
    }

    public func connect(peripheral: CBPeripheral,
                        password: String,
                        sucBlock: @escaping (CBPeripheral) -> Void,
                        failedBlock: @escaping @Sendable (Error) -> Void) {
        guard !password.isEmpty,
              password.utf16.count <= 16,
              MKSwiftBleSDKAdopter.asciiString(password) else {
            operationFailedBlock(
                message: "The password should be no more than 16 characters.",
                failedBlock: failedBlock
            )
            return
        }
        self.password = ""
        self.password = password
        connectInternal(peripheral: peripheral, successBlock: { [weak self] peripheral in
            guard let self else { return }
            self.sucBlock = nil
            self.failedBlock = nil
            sucBlock(peripheral)
        }, failedBlock: { [weak self] error in
            guard let self else { return }
            self.sucBlock = nil
            self.failedBlock = nil
            failedBlock(error)
        })
    }

    public func connect(peripheral: CBPeripheral,
                        sucBlock: @escaping (CBPeripheral) -> Void,
                        failedBlock: @escaping @Sendable (Error) -> Void) {
        self.password = ""
        connectInternal(peripheral: peripheral, successBlock: { [weak self] peripheral in
            guard let self else { return }
            self.sucBlock = nil
            self.failedBlock = nil
            sucBlock(peripheral)
        }, failedBlock: { [weak self] error in
            guard let self else { return }
            self.sucBlock = nil
            self.failedBlock = nil
            failedBlock(error)
        })
    }

    public func disconnect() {
        MKSwiftBleBaseCentralManager.shared.disconnect()
    }

    public func addTask(taskID: MKBXTOperationID,
                        characteristic: CBCharacteristic,
                        commandData: String,
                        successBlock: @escaping (Any) -> Void,
                        failureBlock: @escaping (Error) -> Void) {
        guard let operation = generateOperation(
            operationID: taskID,
            characteristic: characteristic,
            commandData: commandData,
            successBlock: successBlock,
            failureBlock: failureBlock
        ) else { return }
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    public func addReadTask(taskID: MKBXTOperationID,
                            characteristic: CBCharacteristic,
                            successBlock: @escaping (Any) -> Void,
                            failureBlock: @escaping (Error) -> Void) {
        guard let operation = generateReadOperation(
            operationID: taskID,
            characteristic: characteristic,
            successBlock: successBlock,
            failureBlock: failureBlock
        ) else { return }
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    public func addCharacteristicWriteBlock(_ block: ((CBPeripheral, CBCharacteristic, Error?) -> Void)?) {
        characteristicWriteBlock = nil
        characteristicWriteBlock = block
    }

    @discardableResult
    public func notifyThreeAxisData(_ notify: Bool) -> Bool {
        guard connectStatus == .connected,
              let peripheral = peripheral(),
              let characteristic = peripheral.bxt_threeSensor else { return false }
        peripheral.setNotifyValue(notify, for: characteristic)
        return true
    }

    @discardableResult
    public func notifyHallSensorData(_ notify: Bool) -> Bool {
        guard connectStatus == .connected,
              let peripheral = peripheral(),
              let characteristic = peripheral.bxt_hallSensor else { return false }
        peripheral.setNotifyValue(notify, for: characteristic)
        return true
    }

    private func connectInternal(peripheral: CBPeripheral,
                                 successBlock: @escaping (CBPeripheral) -> Void,
                                 failedBlock: @escaping @Sendable (Error) -> Void) {
        sucBlock = nil
        sucBlock = successBlock
        self.failedBlock = nil
        self.failedBlock = failedBlock

        let bxtPeripheral = MKBXTPeripheral(peripheral: peripheral)
        Task { @MainActor in
            do {
                let connectedPeripheral = try await MKSwiftBleBaseCentralManager.shared.connectDevice(bxtPeripheral)
                if !self.password.isEmpty, self.password.utf16.count <= 16 {
                    self.sendPasswordToDevice()
                    return
                }
                self.runOnMain {
                    self.connectStatus = .connected
                    NotificationCenter.default.post(name: .mk_bxt_peripheralConnectStateChanged, object: nil)
                    self.sucBlock?(connectedPeripheral)
                }
            } catch {
                failedBlock(error)
            }
        }
    }

    private func sendPasswordToDevice() {
        var lenString = String(format: "%1lx", UInt(password.utf16.count))
        if lenString.count == 1 {
            lenString = "0" + lenString
        }
        var commandData = "ea0151" + lenString
        for codeUnit in password.utf16 {
            commandData += String(format: "%1lx", UInt(codeUnit))
        }

        let operation = MKBXTOperation(operationID: .connectPassword, commandBlock: {
            if let characteristic = MKSwiftBleBaseCentralManager.shared.peripheral()?.bxt_password {
                MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(
                    commandData,
                    characteristic: characteristic,
                    type: .withResponse
                )
            }
        }, completeBlock: { [weak self] error, returnData in
            guard let self else { return }
            let result = returnData as? [String: Any]
            if error != nil || !MKValidator.isValidDictionary(result) || !(result?["success"] as? Bool ?? false) {
                self.operationFailedBlock(message: "Password Error", failedBlock: self.failedBlock)
                return
            }
            self.runOnMain {
                self.connectStatus = .connected
                NotificationCenter.default.post(name: .mk_bxt_peripheralConnectStateChanged, object: nil)
                if let peripheral = MKSwiftBleBaseCentralManager.shared.peripheral() {
                    self.sucBlock?(peripheral)
                }
            }
        })
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    private func confirmNeedPassword() {
        let commandData = "ea005300"
        let operation = MKBXTOperation(operationID: .readNeedPassword, commandBlock: {
            if let characteristic = MKSwiftBleBaseCentralManager.shared.peripheral()?.bxt_password {
                MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(
                    commandData,
                    characteristic: characteristic,
                    type: .withResponse
                )
            }
        }, completeBlock: { [weak self] _, returnData in
            guard let self else { return }
            self.runOnMain {
                self.needPasswordBlock?(returnData as? [String: Any] ?? [:])
            }
        })
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    private func generateOperation(operationID: MKBXTOperationID,
                                   characteristic: CBCharacteristic,
                                   commandData: String,
                                   successBlock: @escaping (Any) -> Void,
                                   failureBlock: @escaping (Error) -> Void) -> MKBXTOperation? {
        guard MKSwiftBleBaseCentralManager.shared.readyToCommunication else {
            operationFailedBlock(
                message: "The current connection device is in disconnect",
                failedBlock: failureBlock
            )
            return nil
        }
        guard !commandData.isEmpty else {
            operationFailedBlock(message: "The data sent to the device cannot be empty", failedBlock: failureBlock)
            return nil
        }

        return MKBXTOperation(operationID: operationID, commandBlock: {
            MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(
                commandData,
                characteristic: characteristic,
                type: .withResponse
            )
        }, completeBlock: { [weak self] error, returnData in
            guard let self else { return }
            if let error {
                self.runOnMain {
                    failureBlock(error)
                }
                return
            }
            guard let returnData else {
                self.operationFailedBlock(message: "Request data error", failedBlock: failureBlock)
                return
            }
            let resultDic: [String: Any] = [
                "msg": "success",
                "code": "1",
                "result": returnData
            ]
            self.runOnMain {
                successBlock(resultDic)
            }
        })
    }

    private func generateReadOperation(operationID: MKBXTOperationID,
                                       characteristic: CBCharacteristic,
                                       successBlock: @escaping (Any) -> Void,
                                       failureBlock: @escaping (Error) -> Void) -> MKBXTOperation? {
        guard MKSwiftBleBaseCentralManager.shared.readyToCommunication else {
            operationFailedBlock(
                message: "The current connection device is in disconnect",
                failedBlock: failureBlock
            )
            return nil
        }

        return MKBXTOperation(operationID: operationID, commandBlock: {
            MKSwiftBleBaseCentralManager.shared.peripheral()?.readValue(for: characteristic)
        }, completeBlock: { [weak self] error, returnData in
            guard let self else { return }
            if let error {
                self.runOnMain {
                    failureBlock(error)
                }
                return
            }
            guard let returnData else {
                self.operationFailedBlock(message: "Request data error", failedBlock: failureBlock)
                return
            }
            let resultDic: [String: Any] = [
                "msg": "success",
                "code": "1",
                "result": returnData
            ]
            self.runOnMain {
                successBlock(resultDic)
            }
        })
    }

    private func clearAllParams() {
        sucBlock = nil
        failedBlock = nil
        characteristicWriteBlock = nil
        if needPasswordBlock == nil { return }
        disconnect()
        needPasswordBlock = nil
        readingNeedPassword = false
    }

    private func operationFailedBlock(message: String, failedBlock: ((Error) -> Void)?) {
        let error = NSError(
            domain: "com.moko.BXBCentralManager",
            code: -999,
            userInfo: ["errorInfo": message]
        )
        runOnMain {
            failedBlock?(error)
        }
    }

    private func runOnMain(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }

    private func convertAdvInfoToDict(_ info: MKBleAdvInfo) -> [String: Any] {
        var dict: [String: Any] = [:]
        if let localName = info.localName {
            dict[CBAdvertisementDataLocalNameKey] = localName
        }
        if let serviceUUIDs = info.serviceUUIDs {
            dict[CBAdvertisementDataServiceUUIDsKey] = serviceUUIDs
        }
        if let serviceData = info.serviceData {
            dict[CBAdvertisementDataServiceDataKey] = serviceData
        }
        if let manufacturerData = info.manufacturerData {
            dict[CBAdvertisementDataManufacturerDataKey] = manufacturerData
        }
        if let txPowerLevel = info.txPowerLevel {
            dict[CBAdvertisementDataTxPowerLevelKey] = NSNumber(value: txPowerLevel)
        }
        if let isConnectable = info.isConnectable {
            dict[CBAdvertisementDataIsConnectable] = isConnectable
        }
        return dict
    }
}

extension MKBXTCentralManager: MKSwiftBleCentralManagerProtocol {
    public func centralManagerDiscoverPeripheral(_ peripheral: CBPeripheral,
                                                 advertisementData: MKBleAdvInfo) {
        DispatchQueue.global().async { [weak self] in
            guard let self else { return }
            let advDict = self.convertAdvInfoToDict(advertisementData)
            print("\(advDict)")
            let deviceList = MKBXTBaseBeacon.parseAdvData(advDict)
            for beacon in deviceList {
                beacon.identifier = peripheral.identifier.uuidString
                beacon.rssi = advertisementData.rssi
                beacon.peripheral = peripheral
                beacon.deviceName = advertisementData.localName
                beacon.connectEnable = advertisementData.isConnectable ?? false
            }
            if self.delegate != nil {
                DispatchQueue.main.async {
                    self.delegate?.mk_bxt_receiveBeacon(deviceList)
                }
            }
        }
    }

    public func centralManagerStartScan() {
        delegate?.mk_bxt_startScan()
    }

    public func centralManagerStopScan() {
        delegate?.mk_bxt_stopScan()
    }

    public func centralManagerStateChanged(_ state: MKSwiftCentralManagerState) {
        NotificationCenter.default.post(name: .mk_bxt_centralManagerStateChanged, object: nil)
    }

    public func peripheralConnectStateChanged(_ state: MKSwiftPeripheralConnectState) {
        if readingNeedPassword { return }
        switch state {
        case .unknown:
            connectStatus = .unknown
        case .connecting:
            connectStatus = .connecting
        case .disconnect:
            connectStatus = .disconnect
        case .connectedFailed:
            connectStatus = .connectedFailed
        case .connected:
            break
        }
        NotificationCenter.default.post(name: .mk_bxt_peripheralConnectStateChanged, object: nil)
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didUpdateValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            print("+++++++++++++++++接收数据出错")
            return
        }
        guard let value = characteristic.value else { return }
        let content = MKSwiftBleSDKAdopter.hexStringFromData(value)

        switch characteristic.uuid.uuidString.uppercased() {
        case "AA02":
            NotificationCenter.default.post(
                name: .mk_bxt_deviceDisconnectType,
                object: nil,
                userInfo: ["type": content.bleSubstring(from: 8, length: 2)]
            )
        case "AA06":
            let xData = MKSwiftBleSDKAdopter.signedHexTurnToInt(content.bleSubstring(from: 8, length: 4))
            let yData = MKSwiftBleSDKAdopter.signedHexTurnToInt(content.bleSubstring(from: 12, length: 4))
            let zData = MKSwiftBleSDKAdopter.signedHexTurnToInt(content.bleSubstring(from: 16, length: 4))
            NotificationCenter.default.post(
                name: .mk_bxt_receiveThreeAxisData,
                object: nil,
                userInfo: ["xData": "\(xData)", "yData": "\(yData)", "zData": "\(zData)"]
            )
        case "AA08":
            let moved = content.bleSubstring(from: 8, length: 2) == "01"
            NotificationCenter.default.post(
                name: .mk_bxt_receiveHallSensorStatusChanged,
                object: nil,
                userInfo: ["moved": moved]
            )
        default:
            break
        }
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didWriteValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        characteristicWriteBlock?(peripheral, characteristic, error)
        if error != nil {
            print("+++++++++++++++++发送数据出错")
            return
        }
    }
}
