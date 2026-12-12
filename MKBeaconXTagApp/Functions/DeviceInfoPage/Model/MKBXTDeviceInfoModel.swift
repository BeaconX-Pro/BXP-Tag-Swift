import Foundation

public final class MKBXTDeviceInfoModel: NSObject, @unchecked Sendable {
    public var software = ""
    public var firmware = ""
    public var hardware = ""
    public var voltage = ""
    public var macAddress = ""
    public var productMode = ""
    public var manu = ""
    public var manuDate = ""

    private let readQueue = DispatchQueue(label: "deviceInfoParamsQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    public func readData(sucBlock: @escaping @Sendable () -> Void,
                         failedBlock: @escaping @Sendable (Error) -> Void) {
        readQueue.async {
            guard self.readMacAddress() else {
                self.operationFailedBlockWithMsg("Read mac address error", block: failedBlock)
                return
            }
            guard self.readBatteryVoltage() else {
                self.operationFailedBlockWithMsg("Read battery voltage error", block: failedBlock)
                return
            }
            guard self.readDeviceModel() else {
                self.operationFailedBlockWithMsg("Read device model error", block: failedBlock)
                return
            }
            guard self.readSoftware() else {
                self.operationFailedBlockWithMsg("Read software error", block: failedBlock)
                return
            }
            guard self.readHardware() else {
                self.operationFailedBlockWithMsg("Read hardware error", block: failedBlock)
                return
            }
            guard self.readFirmware() else {
                self.operationFailedBlockWithMsg("Read firmware error", block: failedBlock)
                return
            }
            guard self.readManu() else {
                self.operationFailedBlockWithMsg("Read manu error", block: failedBlock)
                return
            }
            guard self.readManuDate() else {
                self.operationFailedBlockWithMsg("Read manu date error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func readMacAddress() -> Bool {
        let success = MKBXTAtomicBool()
        DispatchQueue.main.sync {
            MKBXTInterface.bxt_readMacAddress(sucBlock: { returnData in
                success.value = true
                let result = self.resultDictionary(returnData)
                self.macAddress = self.stringValue(result["macAddress"])
                self.semaphore.signal()
            }, failedBlock: { _ in
                self.semaphore.signal()
            })
        }
        semaphore.wait()
        return success.value
    }

    private func readBatteryVoltage() -> Bool {
        let success = MKBXTAtomicBool()
        DispatchQueue.main.sync {
            MKBXTInterface.bxt_readBatteryVoltage(sucBlock: { returnData in
                success.value = true
                let result = self.resultDictionary(returnData)
                self.voltage = self.stringValue(result["voltage"])
                self.semaphore.signal()
            }, failedBlock: { _ in
                self.semaphore.signal()
            })
        }
        semaphore.wait()
        return success.value
    }

    private func readDeviceModel() -> Bool {
        let success = MKBXTAtomicBool()
        DispatchQueue.main.sync {
            MKBXTInterface.bxt_readDeviceModel(sucBlock: { returnData in
                success.value = true
                let result = self.resultDictionary(returnData)
                self.productMode = self.stringValue(result["modeID"])
                self.semaphore.signal()
            }, failedBlock: { _ in
                self.semaphore.signal()
            })
        }
        semaphore.wait()
        return success.value
    }

    private func readSoftware() -> Bool {
        let success = MKBXTAtomicBool()
        DispatchQueue.main.sync {
            MKBXTInterface.bxt_readSoftware(sucBlock: { returnData in
                success.value = true
                let result = self.resultDictionary(returnData)
                self.software = self.stringValue(result["software"])
                self.semaphore.signal()
            }, failedBlock: { _ in
                self.semaphore.signal()
            })
        }
        semaphore.wait()
        return success.value
    }

    private func readHardware() -> Bool {
        let success = MKBXTAtomicBool()
        DispatchQueue.main.sync {
            MKBXTInterface.bxt_readHardware(sucBlock: { returnData in
                success.value = true
                let result = self.resultDictionary(returnData)
                self.hardware = self.stringValue(result["hardware"])
                self.semaphore.signal()
            }, failedBlock: { _ in
                self.semaphore.signal()
            })
        }
        semaphore.wait()
        return success.value
    }

    private func readFirmware() -> Bool {
        let success = MKBXTAtomicBool()
        DispatchQueue.main.sync {
            MKBXTInterface.bxt_readFirmware(sucBlock: { returnData in
                success.value = true
                let result = self.resultDictionary(returnData)
                self.firmware = self.stringValue(result["firmware"])
                self.semaphore.signal()
            }, failedBlock: { _ in
                self.semaphore.signal()
            })
        }
        semaphore.wait()
        return success.value
    }

    private func readManu() -> Bool {
        let success = MKBXTAtomicBool()
        DispatchQueue.main.sync {
            MKBXTInterface.bxt_readManufacturer(sucBlock: { returnData in
                success.value = true
                let result = self.resultDictionary(returnData)
                self.manu = self.stringValue(result["manufacturer"])
                self.semaphore.signal()
            }, failedBlock: { _ in
                self.semaphore.signal()
            })
        }
        semaphore.wait()
        return success.value
    }

    private func readManuDate() -> Bool {
        let success = MKBXTAtomicBool()
        DispatchQueue.main.sync {
            MKBXTInterface.bxt_readProductionDate(sucBlock: { returnData in
                success.value = true
                let result = self.resultDictionary(returnData)
                self.manuDate = self.stringValue(result["productionDate"])
                self.semaphore.signal()
            }, failedBlock: { _ in
                self.semaphore.signal()
            })
        }
        semaphore.wait()
        return success.value
    }

    private func resultDictionary(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func stringValue(_ value: Any?) -> String {
        if let value = value as? String { return value }
        if let value = value as? NSNumber { return value.stringValue }
        return ""
    }

    private func operationFailedBlockWithMsg(_ msg: String,
                                             block: @escaping @Sendable (Error) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(
                domain: "deviceInformation",
                code: -999,
                userInfo: ["errorInfo": msg]
            )
            block(error)
        }
    }
}
