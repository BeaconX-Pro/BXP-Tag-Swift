import Foundation
import MKBaseSwiftModule

public final class MKBXTStaticHeartbeatModel: NSObject, @unchecked Sendable {
    public var isOn: Bool = false
    public var cycleTime: String = ""
    public var advDuration: String = ""

    private let readQueue = DispatchQueue(label: "HeartbeatQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    public override init() {
        super.init()
    }

    public func readData(sucBlock: @escaping @Sendable () -> Void,
                         failedBlock: @escaping @Sendable (Error) -> Void) {
        readQueue.async { [weak self] in
            guard let self = self else { return }
            guard self.readParams() else {
                self.operationFailed("Read Parmas Error", failedBlock: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping @Sendable () -> Void,
                           failedBlock: @escaping @Sendable (Error) -> Void) {
        readQueue.async { [weak self] in
            guard let self = self else { return }
            guard self.validParams() else {
                self.operationFailed("Params Error", failedBlock: failedBlock)
                return
            }
            guard self.configParams() else {
                self.operationFailed("Config Parmas Error", failedBlock: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func readParams() -> Bool {
        let success = MKBXTAtomicBool()
        MKBXTInterface.bxt_readStaticHeartbeat(sucBlock: { [weak self] returnData in
            guard let self = self else { return }
            success.value = true
            let result = self.resultDictionary(returnData)
            self.isOn = self.boolValue(result["isOn"])
            self.cycleTime = self.stringValue(result["cycleTime"])
            self.advDuration = self.stringValue(result["advDuration"])
            self.semaphore.signal()
        }, failedBlock: { [weak self] _ in
            self?.semaphore.signal()
        })
        semaphore.wait()
        return success.value
    }

    private func configParams() -> Bool {
        let success = MKBXTAtomicBool()
        MKBXTInterface.bxt_configStaticHeartbeat(isOn,
                                                  cycleTime: Int(cycleTime) ?? 0,
                                                  advDuration: Int(advDuration) ?? 0,
                                                  sucBlock: { [weak self] in
            success.value = true
            self?.semaphore.signal()
        }, failedBlock: { [weak self] _ in
            self?.semaphore.signal()
        })
        semaphore.wait()
        return success.value
    }

    private func validParams() -> Bool {
        guard !cycleTime.isEmpty,
              let cycleTimeValue = Int(cycleTime),
              cycleTimeValue >= 1,
              cycleTimeValue <= 65535 else {
            return false
        }
        guard !advDuration.isEmpty,
              let advDurationValue = Int(advDuration),
              advDurationValue >= 1,
              advDurationValue <= 65535 else {
            return false
        }
        return true
    }

    private func resultDictionary(_ returnData: Any) -> [String: Any] {
        guard let dictionary = returnData as? [String: Any] else { return [:] }
        return dictionary["result"] as? [String: Any] ?? dictionary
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
            let error = NSError(domain: "HeartbeatParams",
                                code: -999,
                                userInfo: ["errorInfo": message])
            failedBlock(error)
        }
    }
}
