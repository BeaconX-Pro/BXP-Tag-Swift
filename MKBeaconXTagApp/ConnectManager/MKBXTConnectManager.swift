import Foundation
@preconcurrency import CoreBluetooth

private final class MKBXTConnectResult: @unchecked Sendable {
    private let lock = NSLock()
    private var storedValue: [String: Any] = [:]

    var value: [String: Any] {
        get {
            lock.lock()
            defer { lock.unlock() }
            return storedValue
        }
        set {
            lock.lock()
            storedValue = newValue
            lock.unlock()
        }
    }
}

public final class MKBXTConnectManager: @unchecked Sendable {
    public static let shared = MKBXTConnectManager()

    public var password = ""
    public var needPassword = false

    private let connectQueue = DispatchQueue(label: "com.moko.connectQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    private init() {}

    public func connectDevice(peripheral: CBPeripheral,
                              password: String,
                              sucBlock: (() -> Void)?,
                              failedBlock: @escaping @Sendable (Error) -> Void) {
        connectQueue.async { [weak self] in
            guard let self else { return }
            let result: [String: Any]
            if !password.isEmpty, password.utf16.count <= 16 {
                result = self.connect(peripheral: peripheral, password: password)
                self.needPassword = true
                self.password = password
            } else {
                result = self.connect(peripheral: peripheral)
                self.needPassword = false
                self.password = ""
            }

            guard result["success"] as? Bool == true else {
                self.operationFailedMsg(result["msg"] as? String ?? "", completeBlock: failedBlock)
                return
            }
            self.runOnMain {
                sucBlock?()
            }
        }
    }

    private func connect(peripheral: CBPeripheral, password: String) -> [String: Any] {
        let connectResult = MKBXTConnectResult()
        MKBXTCentralManager.shared.connect(peripheral: peripheral, password: password, sucBlock: { _ in
            connectResult.value = ["success": true]
            self.semaphore.signal()
        }, failedBlock: { error in
            connectResult.value = [
                "success": false,
                "msg": (error as NSError).userInfo["errorInfo"] as? String ?? ""
            ]
            self.semaphore.signal()
        })
        semaphore.wait()
        return connectResult.value
    }

    private func connect(peripheral: CBPeripheral) -> [String: Any] {
        let connectResult = MKBXTConnectResult()
        MKBXTCentralManager.shared.connect(peripheral: peripheral, sucBlock: { _ in
            connectResult.value = ["success": true]
            self.semaphore.signal()
        }, failedBlock: { error in
            connectResult.value = [
                "success": false,
                "msg": (error as NSError).userInfo["errorInfo"] as? String ?? ""
            ]
            self.semaphore.signal()
        })
        semaphore.wait()
        return connectResult.value
    }

    private func operationFailedMsg(_ msg: String, completeBlock: @escaping (Error) -> Void) {
        runOnMain {
            MKBXTCentralManager.shared.disconnect()
            let error = NSError(
                domain: "connectDevice",
                code: -999,
                userInfo: ["errorInfo": msg]
            )
            completeBlock(error)
        }
    }

    private func runOnMain(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }
}
