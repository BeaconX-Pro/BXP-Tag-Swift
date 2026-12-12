import Foundation
import MKBaseSwiftModule

public final class MKBXTQuickSwitchModel: NSObject, @unchecked Sendable {
    public var connectable: Bool = false
    public var trigger: Bool = false
    public var passwordVerification: Bool = false
    public var scanResponse: Bool = false

    private let readQueue = DispatchQueue(label: "quickSwitchQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    public override init() {
        super.init()
    }

    public func read(sucBlock: @escaping @Sendable () -> Void,
                     failedBlock: @escaping @Sendable (Error) -> Void) {
        readQueue.async { [weak self] in
            guard let self = self else { return }
            guard self.readConnectable() else {
                self.operationFailedBlockWithMsg("Read Connectable Error", block: failedBlock)
                return
            }
            guard self.readTriggerLEDIndicator() else {
                self.operationFailedBlockWithMsg("Read Trigger LED indicator Error", block: failedBlock)
                return
            }
            guard self.readPasswordVerification() else {
                self.operationFailedBlockWithMsg("Read Password verification Error", block: failedBlock)
                return
            }
            guard self.readScanRespons() else {
                self.operationFailedBlockWithMsg("Read Scan Respons Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func readConnectable() -> Bool {
        var success = false
        MKBXTInterface.bxt_readConnectable(sucBlock: { [weak self] returnData in
            guard let self = self else { return }
            success = true
            let result = self.resultDictionary(returnData)
            self.connectable = self.boolValue(result["connectable"])
            self.semaphore.signal()
        }, failedBlock: { [weak self] _ in
            self?.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readTriggerLEDIndicator() -> Bool {
        var success = false
        MKBXTInterface.bxt_readTriggerLEDIndicatorStatus(sucBlock: { [weak self] returnData in
            guard let self = self else { return }
            success = true
            let result = self.resultDictionary(returnData)
            self.trigger = self.boolValue(result["isOn"])
            self.semaphore.signal()
        }, failedBlock: { [weak self] _ in
            self?.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readPasswordVerification() -> Bool {
        var success = false
        MKBXTInterface.bxt_readPasswordVerification(sucBlock: { [weak self] returnData in
            guard let self = self else { return }
            success = true
            let result = self.resultDictionary(returnData)
            self.passwordVerification = self.boolValue(result["isOn"])
            self.semaphore.signal()
        }, failedBlock: { [weak self] _ in
            self?.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readScanRespons() -> Bool {
        var success = false
        MKBXTInterface.bxt_readScanResponsePacket(sucBlock: { [weak self] returnData in
            guard let self = self else { return }
            success = true
            let result = self.resultDictionary(returnData)
            self.scanResponse = self.boolValue(result["isOn"])
            self.semaphore.signal()
        }, failedBlock: { [weak self] _ in
            self?.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func resultDictionary(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func boolValue(_ value: Any?) -> Bool {
        if let value = value as? NSNumber { return value.boolValue }
        if let value = value as? Bool { return value }
        return false
    }

    private func operationFailedBlockWithMsg(_ msg: String,
                                             block: @escaping @Sendable (Error) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "quickSwitchParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
