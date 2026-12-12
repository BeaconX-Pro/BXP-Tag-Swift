import Foundation
import MKBaseSwiftModule

public final class MKBXTAccelerationModel: NSObject, @unchecked Sendable {
    /// LIS3DH / LIS2DH: 0, STK8328: 1
    public var threeAccType: Int = 0
    /// 0:1hz, 1:10hz, 2:25hz, 3:50hz, 4:100hz
    public var samplingRate: Int = 0
    /// 0:±2g, 1:±4g, 2:±8g, 3:±16g
    public var scale: Int = 0
    public var threshold: String = ""
    public var triggerCount: String = ""

    private let readQueue = DispatchQueue(label: "accelerationQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    public override init() {
        super.init()
    }

    public func read(sucBlock: @escaping @Sendable () -> Void,
                     failedBlock: @escaping @Sendable (Error) -> Void) {
        readQueue.async { [weak self] in
            guard let self = self else { return }
            guard self.readThreeAccType() else {
                self.operationFailed("Read Three Acc Type Error", failedBlock: failedBlock)
                return
            }
            guard self.readTriggerParams() else {
                self.operationFailed("Read Params Error", failedBlock: failedBlock)
                return
            }
            guard self.readTriggerCount() else {
                self.operationFailed("Read Motion trigger count Error", failedBlock: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func config(sucBlock: @escaping @Sendable () -> Void,
                       failedBlock: @escaping @Sendable (Error) -> Void) {
        readQueue.async { [weak self] in
            guard let self = self else { return }
            guard self.configTriggerParams() else {
                self.operationFailed("Config Params Error", failedBlock: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func readTriggerParams() -> Bool {
        let success = MKBXTAtomicBool()
        DispatchQueue.main.sync {
            MKBXTInterface.bxt_readThreeAxisDataParams(sucBlock: { [weak self] returnData in
                guard let self = self else { return }
                success.value = true
                let result = self.resultDictionary(returnData)
                self.scale = self.intValue(result["gravityReference"])
                self.samplingRate = self.intValue(result["samplingRate"])
                self.threshold = self.stringValue(result["motionThreshold"])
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
            MKBXTInterface.bxt_readMotionTriggerCount(sucBlock: { [weak self] returnData in
                guard let self = self else { return }
                success.value = true
                let result = self.resultDictionary(returnData)
                self.triggerCount = self.stringValue(result["count"])
                self.semaphore.signal()
            }, failedBlock: { [weak self] _ in
                self?.semaphore.signal()
            })
        }
        semaphore.wait()
        return success.value
    }

    private func configTriggerParams() -> Bool {
        guard let dataRate = MKBXTThreeAxisDataRate(rawValue: samplingRate),
              let acceleration = MKBXTThreeAxisDataAG(rawValue: scale) else {
            return false
        }
        let success = MKBXTAtomicBool()
        DispatchQueue.main.sync {
            MKBXTInterface.bxt_configThreeAxisDataParams(dataRate: dataRate,
                                                          acceleration: acceleration,
                                                          motionThreshold: Int(threshold) ?? 0,
                                                          sucBlock: { [weak self] in
                success.value = true
                self?.semaphore.signal()
            }, failedBlock: { [weak self] _ in
                self?.semaphore.signal()
            })
        }
        semaphore.wait()
        return success.value
    }

    private func readThreeAccType() -> Bool {
        let success = MKBXTAtomicBool()
        DispatchQueue.main.sync {
            MKBXTInterface.bxt_readThreeAxisSensorType(sucBlock: { [weak self] returnData in
                guard let self = self else { return }
                success.value = true
                let result = self.resultDictionary(returnData)
                self.threeAccType = self.intValue(result["type"])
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
        return dictionary["result"] as? [String: Any] ?? dictionary
    }

    private func stringValue(_ value: Any?) -> String {
        if let value = value as? String { return value }
        if let value = value as? NSNumber { return value.stringValue }
        return ""
    }

    private func intValue(_ value: Any?) -> Int {
        if let value = value as? NSNumber { return value.intValue }
        if let value = value as? String { return Int(value) ?? 0 }
        return 0
    }

    private func operationFailed(_ message: String,
                                 failedBlock: @escaping @Sendable (Error) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "acceleration",
                                code: -999,
                                userInfo: ["errorInfo": message])
            failedBlock(error)
        }
    }
}
