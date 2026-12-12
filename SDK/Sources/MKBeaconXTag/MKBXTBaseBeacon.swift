import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBleModule

public enum MKBXTDataFrameType: Int, Sendable {
    case uid = 0
    case url = 1
    case tlm = 2
    case tagInfo = 3
    case beacon = 4
    case productionTest = 5
    case noData = 6
    case unknown = 7
}

open class MKBXTBaseBeacon: NSObject, @unchecked Sendable {
    public var frameType: MKBXTDataFrameType = .unknown
    public var rssi: NSNumber = 0
    public var connectEnable = false
    public var identifier = ""
    public var peripheral: CBPeripheral?
    public var advertiseData: Data?
    public var deviceName: String?

    public override init() {
        super.init()
    }

    public static func parseAdvData(_ advData: [String: Any]) -> [MKBXTBaseBeacon] {
        guard !advData.isEmpty,
              let advDic = advData[CBAdvertisementDataServiceDataKey] as? [CBUUID: Data] else {
            return []
        }

        var beaconList: [MKBXTBaseBeacon] = []
        for (key, value) in advDic {
            if key == CBUUID(string: "FEAA") {
                guard !value.isEmpty else { continue }
                let frameType = fetchFEAAFrameType(value)
                if let beacon = fetchBaseBeacon(frameType: frameType, advData: value) {
                    beaconList.append(beacon)
                }
            } else if key == CBUUID(string: "FEAB") {
                guard !value.isEmpty else { continue }
                let frameType = fetchFEABFrameType(value)
                if let beacon = fetchBaseBeacon(frameType: frameType, advData: value) {
                    if let tempBeacon = beacon as? MKBXTiBeacon {
                        tempBeacon.txPower = advData[CBAdvertisementDataTxPowerLevelKey] as? NSNumber ?? 0
                    }
                    beaconList.append(beacon)
                }
            } else if key == CBUUID(string: "EA01") {
                guard !value.isEmpty else { continue }
                let frameType = fetchEA01FrameType(value)
                if let beacon = fetchBaseBeacon(frameType: frameType, advData: value) {
                    beaconList.append(beacon)
                }
            } else if key == CBUUID(string: "EB01") {
                guard !value.isEmpty else { continue }
                let frameType = fetchEB01FrameType(value)
                if let beacon = fetchBaseBeacon(frameType: frameType, advData: value) {
                    beaconList.append(beacon)
                }
            }
        }
        return beaconList
    }

    public static func parseDataTypeWithSlotData(_ slotData: Data) -> MKBXTDataFrameType {
        guard !slotData.isEmpty else { return .unknown }
        switch slotData[0] {
        case 0x00: return .uid
        case 0x10: return .url
        case 0x20: return .tlm
        case 0x80: return .tagInfo
        case 0x50: return .beacon
        case 0xff: return .noData
        default: return .unknown
        }
    }

    private static func fetchBaseBeacon(frameType: MKBXTDataFrameType, advData: Data) -> MKBXTBaseBeacon? {
        let beacon: MKBXTBaseBeacon?
        switch frameType {
        case .uid:
            beacon = MKBXTUIDBeacon(advData: advData)
        case .url:
            beacon = MKBXTURLBeacon(advData: advData)
        case .tlm:
            beacon = MKBXTTLMBeacon(advData: advData)
        case .tagInfo:
            beacon = MKBXTTagInfoBeacon(advData: advData)
        case .beacon:
            beacon = MKBXTiBeacon(advData: advData)
        case .productionTest:
            beacon = MKBXTProductionTestBeacon(advData: advData)
        default:
            return nil
        }
        beacon?.advertiseData = advData
        beacon?.frameType = frameType
        return beacon
    }

    private static func fetchFEAAFrameType(_ stoneData: Data) -> MKBXTDataFrameType {
        guard !stoneData.isEmpty else { return .unknown }
        switch stoneData[0] {
        case 0x00: return .uid
        case 0x10: return .url
        case 0x20: return .tlm
        default: return .unknown
        }
    }

    private static func fetchFEABFrameType(_ customData: Data) -> MKBXTDataFrameType {
        guard !customData.isEmpty else { return .unknown }
        return customData[0] == 0x50 ? .beacon : .unknown
    }

    private static func fetchEA01FrameType(_ customData: Data) -> MKBXTDataFrameType {
        guard !customData.isEmpty else { return .unknown }
        return customData[0] == 0x80 ? .tagInfo : .unknown
    }

    private static func fetchEB01FrameType(_ customData: Data) -> MKBXTDataFrameType {
        guard !customData.isEmpty else { return .unknown }
        return customData[0] == 0x90 ? .productionTest : .unknown
    }
}

public final class MKBXTUIDBeacon: MKBXTBaseBeacon, @unchecked Sendable {
    public var txPower: NSNumber = 0
    public var namespaceId = ""
    public var instanceId = ""

    public init?(advData: Data) {
        super.init()
        guard advData.count >= 18 else { return nil }
        let bytes = [UInt8](advData)
        let txPowerChar = bytes[1]
        txPower = NSNumber(value: txPowerChar & 0x80 != 0 ? -0x100 + Int(txPowerChar) : Int(txPowerChar))
        namespaceId = bytes[2...11].map { String(format: "%02x", $0) }.joined()
        instanceId = bytes[12...17].map { String(format: "%02x", $0) }.joined()
    }
}

public final class MKBXTURLBeacon: MKBXTBaseBeacon, @unchecked Sendable {
    public var txPower: NSNumber = 0
    public var shortUrl = ""

    public init?(advData: Data) {
        super.init()
        guard advData.count >= 3 else { return nil }
        let bytes = [UInt8](advData)
        let txPowerChar = bytes[1]
        txPower = NSNumber(value: txPowerChar & 0x80 != 0 ? -0x100 + Int(txPowerChar) : Int(txPowerChar))
        var url = MKBXTSDKDataAdopter.getUrlscheme(CChar(bitPattern: bytes[2]))
        for index in 0..<(advData.count - 3) {
            url += MKBXTSDKDataAdopter.getEncodedString(CChar(bitPattern: bytes[index + 3]))
        }
        shortUrl = url
    }
}

public final class MKBXTTLMBeacon: MKBXTBaseBeacon, @unchecked Sendable {
    public var version: NSNumber = 0
    public var mvPerbit: NSNumber = 0
    public var temperature: NSNumber = 0
    public var advertiseCount: NSNumber = 0
    public var deciSecondsSinceBoot: NSNumber = 0

    public init?(advData: Data) {
        super.init()
        guard advData.count >= 14 else { return nil }
        let bytes = [UInt8](advData)
        version = NSNumber(value: Int(bytes[1]))
        mvPerbit = NSNumber(value: (Int(bytes[2]) << 8) + Int(bytes[3]))

        let temperatureInt = bytes[4]
        if temperatureInt & 0x80 != 0 {
            temperature = NSNumber(value: Float(-0x100 + Int(temperatureInt)) + Float(bytes[5]) / 256.0)
        } else {
            temperature = NSNumber(value: Float(temperatureInt) + Float(bytes[5]) / 256.0)
        }

        let count = Float(bytes[6]) * 16777216.0
            + Float(bytes[7]) * 65536.0
            + Float(bytes[8]) * 256.0
            + Float(bytes[9])
        advertiseCount = NSNumber(value: Int(count))

        let deciSeconds = (Float(Int(bytes[10]) * 16777216)
            + Float(Int(bytes[11]) * 65536)
            + Float(Int(bytes[12]) * 256)
            + Float(bytes[13])) / 10.0
        deciSecondsSinceBoot = NSNumber(value: deciSeconds)
    }
}

public final class MKBXTTagInfoBeacon: MKBXTBaseBeacon, @unchecked Sendable {
    public var magnetStatus = false
    public var moved = false
    public var triaxialSensor = false
    public var hallSensorCount = ""
    public var movedCount = ""
    public var xData = ""
    public var yData = ""
    public var zData = ""
    public var battery = ""
    public var tagID = ""

    public init?(advData: Data) {
        super.init()
        guard advData.count >= 16 else { return nil }
        var content = MKSwiftBleSDKAdopter.hexStringFromData(advData)
        content = String(content.dropFirst(2))

        let state = content.bleSubstring(from: 0, length: 2)
        let binary = MKSwiftBleSDKAdopter.binaryByhex(state)
        magnetStatus = binary.bleSubstring(from: 7, length: 1) == "1"
        moved = binary.bleSubstring(from: 6, length: 1) == "1"
        triaxialSensor = binary.bleSubstring(from: 5, length: 1) == "1"
        hallSensorCount = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
            content, range: NSRange(location: 2, length: 4)
        )
        movedCount = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
            content, range: NSRange(location: 6, length: 4)
        )
        xData = "\(MKSwiftBleSDKAdopter.signedHexTurnToInt(content.bleSubstring(from: 10, length: 4)))"
        yData = "\(MKSwiftBleSDKAdopter.signedHexTurnToInt(content.bleSubstring(from: 14, length: 4)))"
        zData = "\(MKSwiftBleSDKAdopter.signedHexTurnToInt(content.bleSubstring(from: 18, length: 4)))"
        battery = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
            content, range: NSRange(location: 30, length: 4)
        )
        tagID = content.bleSubstring(from: 34, length: content.count - 34)
    }
}

public final class MKBXTiBeacon: MKBXTBaseBeacon, @unchecked Sendable {
    public var rssi1M: NSNumber = 0
    public var txPower: NSNumber = 0
    public var interval = ""
    public var major = ""
    public var minor = ""
    public var uuid = ""

    public init?(advData: Data) {
        super.init()
        guard advData.count >= 7 else { return nil }
        let bytes = [UInt8](advData)
        let txPowerChar = bytes[1]
        rssi1M = NSNumber(value: txPowerChar & 0x80 != 0 ? -0x100 + Int(txPowerChar) : Int(txPowerChar))

        let content = MKSwiftBleSDKAdopter.hexStringFromData(advData)
        let temp = content.bleSubstring(from: 4, length: content.count - 4)
        interval = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
            temp, range: NSRange(location: 0, length: 2)
        )
        var array = [
            temp.bleSubstring(from: 2, length: 8),
            temp.bleSubstring(from: 10, length: 4),
            temp.bleSubstring(from: 14, length: 4),
            temp.bleSubstring(from: 18, length: 4),
            temp.bleSubstring(from: 22, length: 12)
        ]
        array.insert("-", at: 1)
        array.insert("-", at: 3)
        array.insert("-", at: 5)
        array.insert("-", at: 7)
        uuid = array.joined().uppercased()
        major = "\(strtoul(temp.bleSubstring(from: 34, length: 4), nil, 16))"
        minor = "\(strtoul(temp.bleSubstring(from: 38, length: 4), nil, 16))"
    }
}

public final class MKBXTProductionTestBeacon: MKBXTBaseBeacon, @unchecked Sendable {
    public var battery = ""
    public var macAddress = ""

    public init?(advData: Data) {
        super.init()
        guard advData.count >= 8 else { return nil }
        let content = MKSwiftBleSDKAdopter.hexStringFromData(advData)
        battery = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
            content, range: NSRange(location: 2, length: 4)
        )
        let tempMac = content.bleSubstring(from: 6, length: 12).uppercased()
        macAddress = [
            tempMac.bleSubstring(from: 0, length: 2),
            tempMac.bleSubstring(from: 2, length: 2),
            tempMac.bleSubstring(from: 4, length: 2),
            tempMac.bleSubstring(from: 6, length: 2),
            tempMac.bleSubstring(from: 8, length: 2),
            tempMac.bleSubstring(from: 10, length: 2)
        ].joined(separator: ":")
    }
}
