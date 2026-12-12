//
//  MKBXTInterface+MKBXTConfig.swift
//  MKBeaconXTagSwiftProject
//

import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBleModule

public extension MKBXTInterface {

    // MARK: - AA01 Custom

    static func bxt_configThreeAxisDataParams(dataRate: MKBXTThreeAxisDataRate,
                                              acceleration: MKBXTThreeAxisDataAG,
                                              motionThreshold: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        guard motionThreshold >= 1, motionThreshold <= 255 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let rate = MKBXTSDKDataAdopter.fetchThreeAxisDataRate(dataRate)
        let ag = MKBXTSDKDataAdopter.fetchThreeAxisDataAG(acceleration)
        let threshold = MKSwiftBleSDKAdopter.fetchHexValue(UInt(motionThreshold), byteLen: 1)
        let commandString = "ea012103" + rate + ag + threshold
        configData(taskID: .configThreeAxisDataParams,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configSlotParam(index: Int,
                                    advInterval: Int,
                                    advDuration: Int,
                                    standbyDuration: Int,
                                    rssi: Int,
                                    txPower: MKBXTTxPower,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        guard index >= 0, index <= 5,
              advInterval >= 1, advInterval <= 100,
              advDuration >= 1, advDuration <= 65535,
              standbyDuration >= 0, standbyDuration <= 65535,
              rssi >= -127, rssi <= 0 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let indexValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(index), byteLen: 1)
        let advIntervalValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(advInterval), byteLen: 1)
        let advDurationValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(advDuration), byteLen: 2)
        let standbyDurationValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(standbyDuration), byteLen: 2)
        let rssiValue = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(rssi)
        let txPowerValue = MKBXTSDKDataAdopter.fetchTxPower(txPower)
        let commandString = "ea012208" + indexValue + advIntervalValue + advDurationValue
            + standbyDurationValue + rssiValue + txPowerValue
        configData(taskID: .configSlotParam,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configSlotNoData(index: Int,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        guard index >= 0, index <= 5 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let indexValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(index), byteLen: 1)
        let commandString = "ea012302" + indexValue + "ff"
        configData(taskID: .configSlotData,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configSlotUID(index: Int,
                                  namespaceID: String,
                                  instanceID: String,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        guard index >= 0, index <= 5 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        guard namespaceID.utf16.count == 20,
              MKSwiftBleSDKAdopter.checkHexCharacter(namespaceID),
              instanceID.utf16.count == 12,
              MKSwiftBleSDKAdopter.checkHexCharacter(instanceID) else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let indexValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(index), byteLen: 1)
        let commandString = "ea012312" + indexValue + "00" + namespaceID + instanceID
        configData(taskID: .configSlotData,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configSlotURL(index: Int,
                                  urlType: MKBXTURLHeaderType,
                                  urlContent: String,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        guard index >= 0, index <= 5 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let urlString = MKBXTSDKDataAdopter.fetchUrlString(urlType, urlContent: urlContent)
        guard !urlString.isEmpty else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let indexValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(index), byteLen: 1)
        let totalLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(urlString.utf16.count / 2 + 2), byteLen: 1)
        let commandString = "ea0123" + totalLen + indexValue + "10" + urlString
        configData(taskID: .configSlotData,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configSlotTLM(index: Int,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        guard index >= 0, index <= 5 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let indexValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(index), byteLen: 1)
        let commandString = "ea012302" + indexValue + "20"
        configData(taskID: .configSlotData,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configSlotBeacon(index: Int,
                                     major: Int,
                                     minor: Int,
                                     uuid: String,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        guard index >= 0, index <= 5,
              major >= 0, major <= 65535,
              minor >= 0, minor <= 65535,
              !uuid.isEmpty, uuid.utf16.count == 32,
              MKSwiftBleSDKAdopter.checkHexCharacter(uuid) else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let indexValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(index), byteLen: 1)
        let majorValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(major), byteLen: 2)
        let minorValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minor), byteLen: 2)
        let commandString = "ea012316" + indexValue + "50" + majorValue + minorValue + uuid
        configData(taskID: .configSlotData,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configSlotTagInfo(index: Int,
                                      deviceName: String,
                                      tagID: String,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        guard index >= 0, index <= 5,
              !deviceName.isEmpty, deviceName.utf16.count <= 20 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        guard !tagID.isEmpty, tagID.utf16.count <= 12, tagID.utf16.count % 2 == 0 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let indexValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(index), byteLen: 1)
        var tempString = ""
        for codeUnit in deviceName.utf16 {
            tempString += String(format: "%1lx", UInt(codeUnit))
        }
        let nameLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(deviceName.utf16.count), byteLen: 1)
        let tagIDLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tagID.utf16.count / 2), byteLen: 1)
        let totalLen = deviceName.utf16.count + tagID.utf16.count / 2 + 4
        let totalLenValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(totalLen), byteLen: 1)
        let commandString = "ea0123" + totalLenValue + indexValue + "80" + nameLen
            + tempString + tagIDLen + tagID
        configData(taskID: .configSlotData,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configSlotTriggerClose(index: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        guard index >= 0, index <= 5 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let indexValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(index), byteLen: 1)
        let commandString = "ea012402" + indexValue + "00"
        configData(taskID: .configSlotTriggerParams,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configSlotTriggerMotionDetection(index: Int,
                                                     start: Bool,
                                                     advInterval: Int,
                                                     staticInterval: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        guard index >= 0, index <= 5,
              advInterval >= 0, advInterval <= 65535,
              staticInterval >= 1, staticInterval <= 65535 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let indexValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(index), byteLen: 1)
        let startValue = start ? "01" : "00"
        let advIntervalValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(advInterval), byteLen: 2)
        let staticIntervalValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(staticInterval), byteLen: 2)
        let commandString = "ea012407" + indexValue + "05" + startValue + advIntervalValue + staticIntervalValue
        configData(taskID: .configSlotTriggerParams,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configSlotTriggerMagneticDetection(index: Int,
                                                       start: Bool,
                                                       advInterval: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        guard index >= 0, index <= 5,
              advInterval >= 0, advInterval <= 65535 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let indexValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(index), byteLen: 1)
        let startValue = start ? "01" : "00"
        let advIntervalValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(advInterval), byteLen: 2)
        let commandString = "ea012405" + indexValue + "06" + startValue + advIntervalValue
        configData(taskID: .configSlotTriggerParams,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configConnectable(_ connectable: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = connectable ? "ea01250101" : "ea01250100"
        configData(taskID: .configConnectable,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configPowerOff(sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        configData(taskID: .powerOff,
                   data: "ea012600",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_factoryReset(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configData(taskID: .factoryReset,
                   data: "ea012800",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configPowerOffByHallSensor(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ea01290101" : "ea01290100"
        configData(taskID: .configPowerOffByHallSensor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configScanResponsePacket(_ isOn: Bool,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ea012f0101" : "ea012f0100"
        configData(taskID: .configScanResponsePacket,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configTriggerLEDIndicatorStatus(_ isOn: Bool,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ea01320101" : "ea01320100"
        configData(taskID: .configTriggerLEDIndicatorStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_clearMotionTriggerCount(sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        configData(taskID: .clearMotionTriggerCount,
                   data: "ea014d00",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_clearHallTriggerCount(sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        configData(taskID: .clearHallTriggerCount,
                   data: "ea014e00",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configRemoteReminderLEDNotiParams(blinkingTime: Int,
                                                      blinkingInterval: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        guard blinkingTime >= 1, blinkingTime <= 600,
              blinkingInterval >= 1, blinkingInterval <= 100 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let time = MKSwiftBleSDKAdopter.fetchHexValue(UInt(blinkingTime), byteLen: 2)
        let interval = MKSwiftBleSDKAdopter.fetchHexValue(UInt(blinkingInterval * 100), byteLen: 2)
        let commandString = "ea01590503" + interval + time
        configData(taskID: .configRemoteReminderLEDNotiParams,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_configStaticHeartbeat(_ isOn: Bool,
                                          cycleTime: Int,
                                          advDuration: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        guard cycleTime >= 1, cycleTime <= 65535,
              advDuration >= 1, advDuration <= 65535 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let cycleHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(cycleTime), byteLen: 2)
        let durationHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(advDuration), byteLen: 2)
        let commandString = "ea015a05" + (isOn ? "01" : "00") + cycleHex + durationHex
        configData(taskID: .configStaticHeartbeat,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    static func bxt_resetBattery(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configData(taskID: .resetBattery,
                   data: "ea015e0101",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - AA07 Password

    static func bxt_configConnectPassword(_ password: String,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        guard !password.isEmpty, password.utf16.count <= 16 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        var commandData = ""
        for codeUnit in password.utf16 {
            commandData += String(format: "%1lx", UInt(codeUnit))
        }
        var lenString = String(password.utf16.count, radix: 16)
        if lenString.count == 1 {
            lenString = "0" + lenString
        }
        let commandString = "ea0152" + lenString + commandData
        configPasswordData(taskID: .configConnectPassword,
                           data: commandString,
                           sucBlock: sucBlock,
                           failedBlock: failedBlock)
    }

    static func bxt_configPasswordVerification(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ea01530101" : "ea01530100"
        configPasswordData(taskID: .configPasswordVerification,
                           data: commandString,
                           sucBlock: sucBlock,
                           failedBlock: failedBlock)
    }

    // MARK: - Private

    private static func configData(taskID: MKBXTOperationID,
                                   data: String,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXTCentralManager.shared.peripheral()?.bxt_custom else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXTCentralManager.shared.addTask(taskID: taskID,
                                           characteristic: characteristic,
                                           commandData: data,
                                           successBlock: { returnData in
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let successValue = result?["success"]
            let success = (successValue as? NSNumber)?.boolValue
                ?? (successValue as? NSString)?.boolValue
                ?? false
            guard success else {
                operationSetParamsErrorBlock(failedBlock)
                return
            }
            sucBlock()
        }, failureBlock: failedBlock)
    }

    private static func configPasswordData(taskID: MKBXTOperationID,
                                           data: String,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXTCentralManager.shared.peripheral()?.bxt_password else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXTCentralManager.shared.addTask(taskID: taskID,
                                           characteristic: characteristic,
                                           commandData: data,
                                           successBlock: { returnData in
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let successValue = result?["success"]
            let success = (successValue as? NSNumber)?.boolValue
                ?? (successValue as? NSString)?.boolValue
                ?? false
            guard success else {
                operationSetParamsErrorBlock(failedBlock)
                return
            }
            sucBlock()
        }, failureBlock: failedBlock)
    }

    private static func operationParamsErrorBlock(_ failedBlock: @escaping (Error) -> Void) {
        let error = NSError(domain: "com.moko.BLESDK",
                            code: 10001,
                            userInfo: ["errorInfo": "Params error"])
        failedBlock(error)
    }

    private static func operationSetParamsErrorBlock(_ failedBlock: @escaping (Error) -> Void) {
        let error = NSError(domain: "com.moko.BLESDK",
                            code: -10001,
                            userInfo: ["errorInfo": "Set parameter error"])
        failedBlock(error)
    }

    private static func operationCharacteristicErrorBlock(_ failedBlock: @escaping (Error) -> Void) {
        let error = NSError(domain: "com.moko.BXBCentralManager",
                            code: -999,
                            userInfo: ["errorInfo": "Characteristic error"])
        failedBlock(error)
    }
}
