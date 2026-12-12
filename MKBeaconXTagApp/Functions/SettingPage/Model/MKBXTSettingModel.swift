import Foundation

public final class MKBXTSettingModel: NSObject, @unchecked Sendable {
    public var supportBatteryReset = false
    public var hallStatus = false
    public var supportThreeAcc = false

    private let readQueue = DispatchQueue(label: "settingsQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping @Sendable () -> Void,
                         failedBlock: @escaping @Sendable (Error) -> Void) {
        readQueue.async {
            guard self.readHallSensorState() else {
                self.operationFailedBlockWithMsg("Read Hall Error", block: failedBlock)
                return
            }
            guard self.readSensorType() else {
                self.operationFailedBlockWithMsg("Read Sensor Type Error", block: failedBlock)
                return
            }
            _ = self.readBatteryMode()
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func readBatteryMode() -> Bool {
        let success = MKBXTAtomicBool()
        MKBXTInterface.bxt_readBatteryMode(sucBlock: { returnData in
            success.value = true
            let result = self.resultDictionary(returnData)
            self.supportBatteryReset = self.intValue(result["mode"]) == 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success.value
    }

    private func readHallSensorState() -> Bool {
        let success = MKBXTAtomicBool()
        MKBXTInterface.bxt_readPowerOffByHallSensor(sucBlock: { returnData in
            success.value = true
            let result = self.resultDictionary(returnData)
            self.hallStatus = self.boolValue(result["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success.value
    }

    private func readSensorType() -> Bool {
        let success = MKBXTAtomicBool()
        MKBXTInterface.bxt_readSensorStatus(sucBlock: { returnData in
            success.value = true
            let result = self.resultDictionary(returnData)
            self.supportThreeAcc = self.boolValue(result["threeAxisAccelerometer"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success.value
    }

    private func resultDictionary(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func boolValue(_ value: Any?) -> Bool {
        if let value = value as? NSNumber { return value.boolValue }
        if let value = value as? String { return NSString(string: value).boolValue }
        return false
    }

    private func intValue(_ value: Any?) -> Int {
        if let value = value as? NSNumber { return value.intValue }
        if let value = value as? String { return Int(value) ?? 0 }
        return 0
    }

    private func operationFailedBlockWithMsg(_ msg: String,
                                             block: @escaping @Sendable (Error) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "settingPage", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
