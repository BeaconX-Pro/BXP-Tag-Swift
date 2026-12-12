import Foundation

public final class MKBXTSlotModel: NSObject, @unchecked Sendable {
    public var slot1: String = ""
    public var slot2: String = ""
    public var slot3: String = ""
    public var slot4: String = ""
    public var slot5: String = ""
    public var slot6: String = ""

    private let readQueue = DispatchQueue(label: "slotTypeQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping @Sendable () -> Void,
                         failedBlock: @escaping @Sendable (Error) -> Void) {
        readQueue.async {
            guard self.readSlotType() else {
                self.operationFailed(msg: "Read Magnet Status Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async { sucBlock() }
        }
    }

    private func readSlotType() -> Bool {
        var success = false
        MKBXTInterface.bxt_readSlotDataType(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            let typeList = result["typeList"] as? [String] ?? []
            self.slot1 = self.fetchSlotType(typeList[0])
            self.slot2 = self.fetchSlotType(typeList[1])
            self.slot3 = self.fetchSlotType(typeList[2])
            self.slot4 = self.fetchSlotType(typeList[3])
            self.slot5 = self.fetchSlotType(typeList[4])
            self.slot6 = self.fetchSlotType(typeList[5])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func fetchSlotType(_ type: String) -> String {
        switch type {
        case "00": return "UID"
        case "10": return "URL"
        case "20": return "TLM"
        case "50": return "iBeacon"
        case "80": return "Tag info"
        case "ff": return "No data"
        default: return ""
        }
    }

    private func operationFailed(msg: String, block: @escaping @Sendable (Error) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "slotType", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
