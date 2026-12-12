import Foundation
import MKBaseSwiftModule

public final class MKBXTHallSensorModel: NSObject, @unchecked Sendable {
    public var status: String = ""
    public var count: String = ""
    public var isOn: Bool = false

    private let readQueue = DispatchQueue(label: "hallSensorQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    public override init() {
        super.init()
    }

    public func read(sucBlock: @escaping @Sendable () -> Void,
                     failedBlock: @escaping @Sendable (Error) -> Void) {
        readQueue.async { [weak self] in
            guard let self = self else { return }
            guard self.readMagnetStatus() else {
                self.operationFailed("Read Magnet Status Error", failedBlock: failedBlock)
                return
            }
            guard self.readTriggerCount() else {
                self.operationFailed("Read Motion trigger count Error", failedBlock: failedBlock)
                return
            }
            guard self.readHallSensorStatus() else {
                self.operationFailed("Read Power off by hall sensor Error", failedBlock: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func readMagnetStatus() -> Bool {
        let success = MKBXTAtomicBool()
        DispatchQueue.main.sync {
            MKBXTInterface.bxt_readMagnetStatus(sucBlock: { [weak self] returnData in
                guard let self = self else { return }
                success.value = true
                let result = self.resultDictionary(returnData)
                let moved = self.boolValue(result["moved"])
                self.status = moved ? "Absent" : "Present"
                self.semaphore.signal()
            }, failedBlock: { [weak self] _ in
                self?.semaphore.signal()
            })
        }
        semaphore.wait()
        return success.value
    }

    private func readTriggerCount() -> Bool {
        let success = MKBXTAtomicBool()
        DispatchQueue.main.sync {
            MKBXTInterface.bxt_readHallTriggerCount(sucBlock: { [weak self] returnData in
                guard let self = self else { return }
                success.value = true
                let result = self.resultDictionary(returnData)
                self.count = self.stringValue(result["count"])
                self.semaphore.signal()
            }, failedBlock: { [weak self] _ in
                self?.semaphore.signal()
            })
        }
        semaphore.wait()
        return success.value
    }

    private func readHallSensorStatus() -> Bool {
        let success = MKBXTAtomicBool()
        DispatchQueue.main.sync {
            MKBXTInterface.bxt_readPowerOffByHallSensor(sucBlock: { [weak self] returnData in
                guard let self = self else { return }
                success.value = true
                let result = self.resultDictionary(returnData)
                self.isOn = self.boolValue(result["isOn"])
                self.semaphore.signal()
            }, failedBlock: { [weak self] _ in
                self?.semaphore.signal()
            })
        }
        semaphore.wait()
        return success.value
    }

    private func resultDictionary(_ returnData: Any) -> [String: Any] {
        guard let dictionary = returnData as? [String: Any] else { return [:] }
        if let result = dictionary["result"] as? [String: Any] {
            return result
        }
        if let result = dictionary["returnData"] as? [String: Any] {
            return result
        }
        return dictionary
    }

    private func stringValue(_ value: Any?) -> String {
        if let value = value as? String { return value }
        if let value = value as? NSNumber { return value.stringValue }
        return ""
    }

    private func boolValue(_ value: Any?) -> Bool {
        if let value = value as? NSNumber { return value.boolValue }
        if let value = value as? String { return NSString(string: value).boolValue }
        return false
    }

    private func operationFailed(_ message: String,
                                 failedBlock: @escaping @Sendable (Error) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "hallSensor",
                                code: -999,
                                userInfo: ["errorInfo": message])
            failedBlock(error)
        }
    }
}
