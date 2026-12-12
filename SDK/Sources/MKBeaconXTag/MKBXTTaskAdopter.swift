import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBleModule

public enum MKBXTTaskAdopter {
    public static func parseReadDataWithCharacteristic(_ characteristic: CBCharacteristic) -> [String: Any] {
        guard let readData = characteristic.value else { return [:] }
        print("+++++\(characteristic.uuid.uuidString)-----\(readData)")

        switch characteristic.uuid.uuidString.uppercased() {
        case "2A24":
            let value = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["modeID": value], operationID: .readDeviceModel)
        case "2A25":
            let value = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["productionDate": value], operationID: .readProductDate)
        case "2A26":
            let value = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["firmware": value], operationID: .readFirmware)
        case "2A27":
            let value = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["hardware": value], operationID: .readHardware)
        case "2A28":
            let value = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["software": value], operationID: .readSoftware)
        case "2A29":
            let value = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["manufacturer": value], operationID: .readManufacturer)
        case "AA01":
            return parseCustomData(readData)
        case "AA07":
            return parsePasswordData(readData)
        case "AA08":
            return parseHallSensorData(readData)
        default:
            return [:]
        }
    }

    public static func parseWriteDataWithCharacteristic(_ characteristic: CBCharacteristic) -> [String: Any] {
        return [:]
    }

    private static func parsePasswordData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        guard readString.bleSubstring(from: 0, length: 2) == "eb" else { return [:] }
        let dataLen = MKSwiftBleSDKAdopter.getDecimalWithHex(
            readString, range: NSRange(location: 6, length: 2)
        )
        guard readData.count == dataLen + 4 else { return [:] }

        let flag = readString.bleSubstring(from: 2, length: 2)
        let cmd = readString.bleSubstring(from: 4, length: 2)
        let content = readString.bleSubstring(from: 8, length: dataLen * 2)
        if flag == "00" {
            return parsePasswordReadData(content, cmd: cmd, data: readData)
        }
        if flag == "01" {
            return parsePasswordConfigData(content, cmd: cmd)
        }
        return [:]
    }

    private static func parsePasswordReadData(_ content: String, cmd: String, data: Data) -> [String: Any] {
        _ = data
        var operationID: MKBXTOperationID = .defaultTask
        var resultDic: [String: Any] = [:]
        if cmd == "53" {
            operationID = .readNeedPassword
            resultDic = ["state": content]
        }
        return dataParserGetDataSuccess(resultDic, operationID: operationID)
    }

    private static func parsePasswordConfigData(_ content: String, cmd: String) -> [String: Any] {
        var operationID: MKBXTOperationID = .defaultTask
        let success = content == "aa"
        if cmd == "51" {
            operationID = .connectPassword
        } else if cmd == "52" {
            operationID = .configConnectPassword
        } else if cmd == "53" {
            operationID = .configPasswordVerification
        }
        return dataParserGetDataSuccess(["success": success], operationID: operationID)
    }

    private static func parseCustomData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        guard readString.bleSubstring(from: 0, length: 2) == "eb" else { return [:] }
        let dataLen = MKSwiftBleSDKAdopter.getDecimalWithHex(
            readString, range: NSRange(location: 6, length: 2)
        )
        guard readData.count == dataLen + 4 else { return [:] }

        let flag = readString.bleSubstring(from: 2, length: 2)
        let cmd = readString.bleSubstring(from: 4, length: 2)
        let content = readString.bleSubstring(from: 8, length: dataLen * 2)
        if flag == "00" {
            return parseCustomReadData(content, cmd: cmd, data: readData)
        }
        if flag == "01" {
            return parseCustomConfigData(content, cmd: cmd)
        }
        return [:]
    }

    private static func parseCustomReadData(_ content: String, cmd: String, data: Data) -> [String: Any] {
        var operationID: MKBXTOperationID = .defaultTask
        var resultDic: [String: Any] = [:]

        if cmd == "20" {
            operationID = .readMacAddress
            let macAddress = [
                content.bleSubstring(from: 0, length: 2),
                content.bleSubstring(from: 2, length: 2),
                content.bleSubstring(from: 4, length: 2),
                content.bleSubstring(from: 6, length: 2),
                content.bleSubstring(from: 8, length: 2),
                content.bleSubstring(from: 10, length: 2)
            ].joined(separator: ":").uppercased()
            resultDic = ["macAddress": macAddress]
        } else if cmd == "21" {
            operationID = .readThreeAxisDataParams
            resultDic = [
                "samplingRate": content.bleSubstring(from: 0, length: 2),
                "gravityReference": content.bleSubstring(from: 2, length: 2),
                "motionThreshold": MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                    content, range: NSRange(location: 4, length: 2)
                )
            ]
        } else if cmd == "22" {
            operationID = .readSlotParams
            let slotIndex = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 0, length: 2)
            )
            let advInterval = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 2, length: 2)
            )
            let advDuration = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 4, length: 4)
            )
            let standbyDuration = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 8, length: 4)
            )
            let rssi = MKSwiftBleSDKAdopter.signedHexTurnToInt(
                content.bleSubstring(from: 12, length: 2)
            )
            let txPower = MKBXTSDKDataAdopter.fetchTxPowerValueString(
                content.bleSubstring(from: 14, length: 2)
            )
            resultDic = [
                "slotIndex": slotIndex,
                "advInterval": advInterval,
                "advDuration": advDuration,
                "standbyDuration": standbyDuration,
                "rssi": "\(rssi)",
                "txPower": txPower
            ]
        } else if cmd == "23" {
            operationID = .readSlotData
            resultDic = MKBXTSDKDataAdopter.parseSlotData(content, advData: data)
        } else if cmd == "24" {
            operationID = .readSlotTriggerParams
            resultDic = MKBXTSDKDataAdopter.parseSlotTriggerParam(content)
        } else if cmd == "25" {
            operationID = .readConnectable
            resultDic = ["connectable": content == "01"]
        } else if cmd == "29" {
            operationID = .readPowerOffByHallSensor
            resultDic = ["isOn": content == "01"]
        } else if cmd == "2f" {
            operationID = .readScanResponsePacket
            resultDic = ["isOn": content == "01"]
        } else if cmd == "31" {
            operationID = .readSlotDataType
            resultDic = ["typeList": [
                content.bleSubstring(from: 0, length: 2),
                content.bleSubstring(from: 2, length: 2),
                content.bleSubstring(from: 4, length: 2),
                content.bleSubstring(from: 6, length: 2),
                content.bleSubstring(from: 8, length: 2),
                content.bleSubstring(from: 10, length: 2)
            ]]
        } else if cmd == "32" {
            operationID = .readTriggerLEDIndicatorStatus
            resultDic = ["isOn": content == "01"]
        } else if cmd == "4a" {
            operationID = .readBatteryVoltage
            resultDic = ["voltage": MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 0, length: content.count)
            )]
        } else if cmd == "4d" {
            operationID = .readMotionTriggerCount
            resultDic = ["count": MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 0, length: content.count)
            )]
        } else if cmd == "4e" {
            operationID = .readHallTriggerCount
            resultDic = ["count": MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 0, length: content.count)
            )]
        } else if cmd == "4f" {
            operationID = .readSensorStatus
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content.bleSubstring(from: 2, length: 2))
            resultDic = [
                "threeAxisAccelerometer": binary.bleSubstring(from: 7, length: 1) == "1",
                "htSensor": binary.bleSubstring(from: 6, length: 1) == "1"
            ]
        } else if cmd == "50" {
            operationID = .readThreeAxisSensorType
            resultDic = ["type": MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 0, length: content.count)
            )]
        } else if cmd == "5a" {
            operationID = .readStaticHeartbeat
            let isOn = content.bleSubstring(from: 0, length: 2) == "01"
            let cycleTime = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 2, length: 4)
            )
            let advDuration = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 6, length: 4)
            )
            resultDic = ["isOn": isOn, "cycleTime": cycleTime, "advDuration": advDuration]
        } else if cmd == "5d" {
            operationID = .readBatteryMode
            resultDic = ["mode": MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 0, length: content.count)
            )]
        }

        return dataParserGetDataSuccess(resultDic, operationID: operationID)
    }

    private static func parseCustomConfigData(_ content: String, cmd: String) -> [String: Any] {
        var operationID: MKBXTOperationID = .defaultTask
        let success = content == "aa"

        if cmd == "01" {
            operationID = .defaultTask
        } else if cmd == "21" {
            operationID = .configThreeAxisDataParams
        } else if cmd == "22" {
            operationID = .configSlotParam
        } else if cmd == "23" {
            operationID = .configSlotData
        } else if cmd == "24" {
            operationID = .configSlotTriggerParams
        } else if cmd == "25" {
            operationID = .configConnectable
        } else if cmd == "26" {
            operationID = .powerOff
        } else if cmd == "28" {
            operationID = .factoryReset
        } else if cmd == "29" {
            operationID = .configPowerOffByHallSensor
        } else if cmd == "2f" {
            operationID = .configScanResponsePacket
        } else if cmd == "32" {
            operationID = .configTriggerLEDIndicatorStatus
        } else if cmd == "4d" {
            operationID = .clearMotionTriggerCount
        } else if cmd == "4e" {
            operationID = .clearHallTriggerCount
        } else if cmd == "59" {
            operationID = .configRemoteReminderLEDNotiParams
        } else if cmd == "5a" {
            operationID = .configStaticHeartbeat
        } else if cmd == "5e" {
            operationID = .resetBattery
        }
        return dataParserGetDataSuccess(["success": success], operationID: operationID)
    }

    private static func parseHallSensorData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        guard readString.bleSubstring(from: 0, length: 2) == "eb" else { return [:] }
        let dataLen = MKSwiftBleSDKAdopter.getDecimalWithHex(
            readString, range: NSRange(location: 6, length: 2)
        )
        guard readData.count == dataLen + 4 else { return [:] }

        let flag = readString.bleSubstring(from: 2, length: 2)
        let cmd = readString.bleSubstring(from: 4, length: 2)
        let content = readString.bleSubstring(from: 8, length: dataLen * 2)
        guard flag == "00" else { return [:] }

        var operationID: MKBXTOperationID = .defaultTask
        var resultDic: [String: Any] = [:]
        if cmd == "05" {
            operationID = .readMagnetStatus
            resultDic = ["moved": content == "01"]
        }
        return dataParserGetDataSuccess(resultDic, operationID: operationID)
    }

    private static func dataParserGetDataSuccess(_ returnData: [String: Any]?,
                                                 operationID: MKBXTOperationID) -> [String: Any] {
        guard let returnData else { return [:] }
        return ["returnData": returnData, "operationID": operationID.rawValue]
    }
}
