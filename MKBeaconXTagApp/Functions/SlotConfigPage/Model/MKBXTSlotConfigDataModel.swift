import Foundation

public final class MKBXTSlotConfigDataModel: NSObject, @unchecked Sendable {
    public var slotList: [String] = []
    public var slotType: MKBXTSlotType = .tlm

    public var advInterval: String = ""
    public var advDuration: String = ""
    public var standbyDuration: String = ""
    public var rssi: Int = 0
    public var txPower: Int = 0

    public var namespaceID: String = ""
    public var instanceID: String = ""

    public var major: String = ""
    public var minor: String = ""
    public var uuid: String = ""

    public var deviceName: String = ""
    public var tagID: String = ""

    public var urlType: Int = 0
    public var urlContent: String = ""

    public var triggerIsOn: Bool = false
    public var triggerType: Int = 0

    public var motionStart: Bool = true
    public var motionStartInterval: String = "60"
    public var motionStartStaticInterval: String = "30"
    public var motionStopStaticInterval: String = "30"

    public var magneticStart: Bool = true
    public var magneticInterval: String = "60"
    public var hallStatus: Bool = false

    private let index: Int
    private let readQueue = DispatchQueue(label: "slotParamsQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    public init(slotIndex: Int) {
        index = slotIndex
        super.init()
    }

    public func read(sucBlock: @escaping @Sendable () -> Void,
                     failedBlock: @escaping @Sendable (Error) -> Void) {
        readQueue.async {
            guard self.readSlotType() else {
                self.operationFailed(msg: "Read Slot Type Error", block: failedBlock)
                return
            }
            guard self.readSlotParams() else {
                self.operationFailed(msg: "Read Slot Params Error", block: failedBlock)
                return
            }
            guard self.readSlotDatas() else {
                self.operationFailed(msg: "Read Slot Datas Error", block: failedBlock)
                return
            }
            guard self.readSlotTrigger() else {
                self.operationFailed(msg: "Read Slot Trigger Error", block: failedBlock)
                return
            }
            guard self.readHallSensorState() else {
                self.operationFailed(msg: "Read Hall Failed", block: failedBlock)
                return
            }
            DispatchQueue.main.async { sucBlock() }
        }
    }

    public func config(sucBlock: @escaping @Sendable () -> Void,
                       failedBlock: @escaping @Sendable (Error) -> Void) {
        readQueue.async {
            guard self.validParams() else {
                self.operationFailed(msg: "Params Error", block: failedBlock)
                return
            }
            guard self.configSlotParams() else {
                self.operationFailed(msg: "Config Slot Params Error", block: failedBlock)
                return
            }

            let dataSuccess: Bool
            switch self.slotType {
            case .tlm: dataSuccess = self.configTLM()
            case .uid: dataSuccess = self.configUID()
            case .url: dataSuccess = self.configURL()
            case .beacon: dataSuccess = self.configBeacon()
            case .tagInfo: dataSuccess = self.configTagInfo()
            case .null: dataSuccess = self.configNoData()
            }
            guard dataSuccess else {
                self.operationFailed(msg: "Config Slot Data Error", block: failedBlock)
                return
            }

            if self.triggerIsOn {
                let triggerSuccess: Bool
                if self.triggerType == 0 {
                    triggerSuccess = self.configMotionTrigger()
                } else if self.triggerType == 1 {
                    triggerSuccess = self.configMagneticTrigger()
                } else {
                    self.operationFailed(msg: "Config Slot Trigger Error", block: failedBlock)
                    return
                }
                guard triggerSuccess else {
                    self.operationFailed(msg: "Config Slot Trigger Error", block: failedBlock)
                    return
                }
            } else {
                guard self.closeTrigger() else {
                    self.operationFailed(msg: "Config Slot Trigger Error", block: failedBlock)
                    return
                }
            }
            DispatchQueue.main.async { sucBlock() }
        }
    }

    private func readSlotType() -> Bool {
        var success = false
        MKBXTInterface.bxt_readSlotDataType(sucBlock: { returnData in
            success = true
            self.slotList = self.result(from: returnData)["typeList"] as? [String] ?? []
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readSlotParams() -> Bool {
        var success = false
        MKBXTInterface.bxt_readSlotParams(index: index, sucBlock: { returnData in
            success = true
            let result = self.result(from: returnData)
            self.advInterval = result["advInterval"] as? String ?? ""
            self.advDuration = result["advDuration"] as? String ?? ""
            self.standbyDuration = result["standbyDuration"] as? String ?? ""
            self.rssi = self.intValue(result["rssi"])
            self.txPower = self.getTxPowerValue(result["txPower"] as? String ?? "")
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configSlotParams() -> Bool {
        var success = false
        let power = MKBXTTxPower(rawValue: txPower) ?? MKBXTTxPower(rawValue: 0)!
        MKBXTInterface.bxt_configSlotParam(index: index,
                                           advInterval: Int(advInterval) ?? 0,
                                           advDuration: Int(advDuration) ?? 0,
                                           standbyDuration: Int(standbyDuration) ?? 0,
                                           rssi: rssi,
                                           txPower: power,
                                           sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readSlotDatas() -> Bool {
        var success = false
        MKBXTInterface.bxt_readSlotData(index: index, sucBlock: { returnData in
            success = true
            self.updateSlotDatas(self.result(from: returnData))
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configTLM() -> Bool {
        var success = false
        MKBXTInterface.bxt_configSlotTLM(index: index, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configUID() -> Bool {
        var success = false
        MKBXTInterface.bxt_configSlotUID(index: index,
                                         namespaceID: namespaceID,
                                         instanceID: instanceID,
                                         sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configURL() -> Bool {
        var success = false
        let headerType = MKBXTURLHeaderType(rawValue: urlType) ?? MKBXTURLHeaderType(rawValue: 0)!
        MKBXTInterface.bxt_configSlotURL(index: index,
                                         urlType: headerType,
                                         urlContent: urlContent,
                                         sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configBeacon() -> Bool {
        var success = false
        MKBXTInterface.bxt_configSlotBeacon(index: index,
                                            major: Int(major) ?? 0,
                                            minor: Int(minor) ?? 0,
                                            uuid: uuid,
                                            sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configTagInfo() -> Bool {
        var success = false
        MKBXTInterface.bxt_configSlotTagInfo(index: index,
                                             deviceName: deviceName,
                                             tagID: tagID,
                                             sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configNoData() -> Bool {
        var success = false
        MKBXTInterface.bxt_configSlotNoData(index: index, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readSlotTrigger() -> Bool {
        var success = false
        MKBXTInterface.bxt_readSlotTriggerParams(index: index, sucBlock: { returnData in
            success = true
            self.updateSlotTrigger(self.result(from: returnData))
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func closeTrigger() -> Bool {
        var success = false
        MKBXTInterface.bxt_configSlotTriggerClose(index: index, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configMotionTrigger() -> Bool {
        var success = false
        let tempValue = motionStart ? motionStartStaticInterval : motionStopStaticInterval
        MKBXTInterface.bxt_configSlotTriggerMotionDetection(index: index,
                                                            start: motionStart,
                                                            advInterval: Int(motionStartInterval) ?? 0,
                                                            staticInterval: Int(tempValue) ?? 0,
                                                            sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func configMagneticTrigger() -> Bool {
        var success = false
        MKBXTInterface.bxt_configSlotTriggerMagneticDetection(index: index,
                                                              start: magneticStart,
                                                              advInterval: Int(magneticInterval) ?? 0,
                                                              sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func readHallSensorState() -> Bool {
        var success = false
        MKBXTInterface.bxt_readPowerOffByHallSensor(sucBlock: { returnData in
            success = true
            self.hallStatus = self.boolValue(self.result(from: returnData)["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return success
    }

    private func updateSlotDatas(_ dic: [String: Any]) {
        guard !dic.isEmpty, let type = dic["slotType"] as? String else { return }
        switch type {
        case "ff":
            slotType = .null
        case "00":
            slotType = .uid
            namespaceID = dic["namespaceID"] as? String ?? ""
            instanceID = dic["instanceID"] as? String ?? ""
        case "10":
            slotType = .url
            urlType = intValue(dic["urlType"])
            urlContent = dic["urlContent"] as? String ?? ""
        case "20":
            slotType = .tlm
        case "50":
            slotType = .beacon
            major = dic["major"] as? String ?? ""
            minor = dic["minor"] as? String ?? ""
            uuid = dic["uuid"] as? String ?? ""
        case "80":
            slotType = .tagInfo
            deviceName = dic["deviceName"] as? String ?? ""
            tagID = dic["tagID"] as? String ?? ""
        default:
            break
        }
    }

    private func updateSlotTrigger(_ dic: [String: Any]) {
        guard !dic.isEmpty, let type = dic["triggerType"] as? String, !type.isEmpty else { return }
        if type == "00" {
            triggerIsOn = false
            return
        }
        if type == "05" {
            triggerIsOn = true
            triggerType = 0
            motionStart = boolValue(dic["start"])
            motionStartInterval = dic["advInterval"] as? String ?? ""
            motionStartStaticInterval = dic["staticInterval"] as? String ?? ""
            motionStopStaticInterval = dic["staticInterval"] as? String ?? ""
            return
        }
        if type == "06" {
            triggerIsOn = true
            triggerType = 1
            magneticStart = boolValue(dic["start"])
            magneticInterval = dic["advInterval"] as? String ?? ""
        }
    }

    private func getTxPowerValue(_ power: String) -> Int {
        switch power {
        case "-20dBm": return 0
        case "-16dBm": return 1
        case "-12dBm": return 2
        case "-8dBm": return 3
        case "-4dBm": return 4
        case "0dBm": return 5
        case "3dBm": return 6
        case "4dBm": return 7
        case "6dBm": return 8
        default: return 0
        }
    }

    private func validParams() -> Bool {
        if slotType == .null { return true }
        guard !advInterval.isEmpty, let interval = Int(advInterval), interval >= 1, interval <= 100 else { return false }
        guard !advDuration.isEmpty, let duration = Int(advDuration), duration >= 1, duration <= 65535 else { return false }
        guard !standbyDuration.isEmpty, let standby = Int(standbyDuration), standby >= 0, standby <= 65535 else { return false }
        if slotType != .tlm && (rssi < -127 || rssi > 0) { return false }

        switch slotType {
        case .uid:
            if namespaceID.isEmpty || namespaceID.count != 20 || instanceID.isEmpty || instanceID.count != 12 {
                return false
            }
        case .url:
            let headerType = MKBXTURLHeaderType(rawValue: urlType) ?? MKBXTURLHeaderType(rawValue: 0)!
            if MKBXTSDKDataAdopter.fetchUrlString(headerType, urlContent: urlContent).isEmpty {
                return false
            }
        case .beacon:
            // The OC source contains standalone NO expressions here and does not return early.
            if major.isEmpty || (Int(major) ?? 0) < 0 || (Int(major) ?? 0) > 65535 { }
            if minor.isEmpty || (Int(minor) ?? 0) < 0 || (Int(minor) ?? 0) > 65535 { }
            if uuid.isEmpty || uuid.count != 32 { }
        case .tagInfo:
            if deviceName.isEmpty || deviceName.count > 20 { return false }
            if tagID.isEmpty || tagID.count > 12 || tagID.count % 2 != 0 { return false }
        default:
            break
        }

        guard triggerIsOn else { return true }
        if triggerType == 0 {
            if motionStart {
                guard !motionStartInterval.isEmpty,
                      let startInterval = Int(motionStartInterval),
                      startInterval >= 0, startInterval <= 65535 else { return false }
                guard !motionStartStaticInterval.isEmpty,
                      let staticInterval = Int(motionStartStaticInterval),
                      staticInterval >= 1, staticInterval <= 65535 else { return false }
            } else {
                guard !motionStopStaticInterval.isEmpty,
                      let staticInterval = Int(motionStopStaticInterval),
                      staticInterval >= 1, staticInterval <= 65535 else { return false }
            }
        } else if triggerType == 1 && magneticStart {
            guard !magneticInterval.isEmpty,
                  let interval = Int(magneticInterval),
                  interval >= 0, interval <= 65535 else { return false }
        }
        return true
    }

    private func result(from returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func intValue(_ value: Any?) -> Int {
        if let string = value as? String { return Int(string) ?? 0 }
        if let number = value as? NSNumber { return number.intValue }
        return 0
    }

    private func boolValue(_ value: Any?) -> Bool {
        if let bool = value as? Bool { return bool }
        if let number = value as? NSNumber { return number.boolValue }
        if let string = value as? String { return (string as NSString).boolValue }
        return false
    }

    private func operationFailed(msg: String, block: @escaping @Sendable (Error) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "slotParams", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
