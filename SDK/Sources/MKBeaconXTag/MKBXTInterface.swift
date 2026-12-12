//
//  MKBXTInterface.swift
//  MKBeaconXTagSwiftProject
//

import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBleModule

public enum MKBXTInterface {

    // MARK: - Device Information

    public static func bxt_readDeviceModel(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXTCentralManager.shared.peripheral()?.bxt_deviceModel else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXTCentralManager.shared.addReadTask(taskID: .readDeviceModel,
                                               characteristic: characteristic,
                                               successBlock: sucBlock,
                                               failureBlock: failedBlock)
    }

    public static func bxt_readProductionDate(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXTCentralManager.shared.peripheral()?.bxt_productDate else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXTCentralManager.shared.addReadTask(taskID: .readProductDate,
                                               characteristic: characteristic,
                                               successBlock: sucBlock,
                                               failureBlock: failedBlock)
    }

    public static func bxt_readFirmware(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXTCentralManager.shared.peripheral()?.bxt_firmware else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXTCentralManager.shared.addReadTask(taskID: .readFirmware,
                                               characteristic: characteristic,
                                               successBlock: sucBlock,
                                               failureBlock: failedBlock)
    }

    public static func bxt_readHardware(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXTCentralManager.shared.peripheral()?.bxt_hardware else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXTCentralManager.shared.addReadTask(taskID: .readHardware,
                                               characteristic: characteristic,
                                               successBlock: sucBlock,
                                               failureBlock: failedBlock)
    }

    public static func bxt_readSoftware(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXTCentralManager.shared.peripheral()?.bxt_software else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXTCentralManager.shared.addReadTask(taskID: .readSoftware,
                                               characteristic: characteristic,
                                               successBlock: sucBlock,
                                               failureBlock: failedBlock)
    }

    public static func bxt_readManufacturer(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXTCentralManager.shared.peripheral()?.bxt_manufacturer else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXTCentralManager.shared.addReadTask(taskID: .readManufacturer,
                                               characteristic: characteristic,
                                               successBlock: sucBlock,
                                               failureBlock: failedBlock)
    }

    // MARK: - Custom

    public static func bxt_readMacAddress(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readMacAddress,
                 cmdFlag: "20",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    public static func bxt_readThreeAxisDataParams(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readThreeAxisDataParams,
                 cmdFlag: "21",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    public static func bxt_readSlotParams(index: Int,
                                          sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        guard index >= 0, index <= 5 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let indexString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(index), byteLen: 1)
        let commandString = "ea002201" + indexString
        guard let characteristic = MKBXTCentralManager.shared.peripheral()?.bxt_custom else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXTCentralManager.shared.addTask(taskID: .readSlotParams,
                                           characteristic: characteristic,
                                           commandData: commandString,
                                           successBlock: sucBlock,
                                           failureBlock: failedBlock)
    }

    public static func bxt_readSlotData(index: Int,
                                        sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        guard index >= 0, index <= 5 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let indexString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(index), byteLen: 1)
        let commandString = "ea002301" + indexString
        guard let characteristic = MKBXTCentralManager.shared.peripheral()?.bxt_custom else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXTCentralManager.shared.addTask(taskID: .readSlotData,
                                           characteristic: characteristic,
                                           commandData: commandString,
                                           successBlock: sucBlock,
                                           failureBlock: failedBlock)
    }

    public static func bxt_readSlotTriggerParams(index: Int,
                                                 sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        guard index >= 0, index <= 5 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let indexString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(index), byteLen: 1)
        let commandString = "ea002401" + indexString
        guard let characteristic = MKBXTCentralManager.shared.peripheral()?.bxt_custom else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXTCentralManager.shared.addTask(taskID: .readSlotTriggerParams,
                                           characteristic: characteristic,
                                           commandData: commandString,
                                           successBlock: sucBlock,
                                           failureBlock: failedBlock)
    }

    public static func bxt_readConnectable(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readConnectable,
                 cmdFlag: "25",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    public static func bxt_readPowerOffByHallSensor(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readPowerOffByHallSensor,
                 cmdFlag: "29",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    public static func bxt_readScanResponsePacket(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readScanResponsePacket,
                 cmdFlag: "2f",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    public static func bxt_readSlotDataType(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readSlotDataType,
                 cmdFlag: "31",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    public static func bxt_readTriggerLEDIndicatorStatus(sucBlock: @escaping (Any) -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readTriggerLEDIndicatorStatus,
                 cmdFlag: "32",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    public static func bxt_readBatteryVoltage(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readBatteryVoltage,
                 cmdFlag: "4a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    public static func bxt_readMotionTriggerCount(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readMotionTriggerCount,
                 cmdFlag: "4d",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    public static func bxt_readHallTriggerCount(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readHallTriggerCount,
                 cmdFlag: "4e",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    public static func bxt_readSensorStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readSensorStatus,
                 cmdFlag: "4f",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    public static func bxt_readThreeAxisSensorType(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readThreeAxisSensorType,
                 cmdFlag: "50",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    public static func bxt_readStaticHeartbeat(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readStaticHeartbeat,
                 cmdFlag: "5a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    public static func bxt_readBatteryMode(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readBatteryMode,
                 cmdFlag: "5d",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - AA07 Password

    public static func bxt_readPasswordVerification(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readPasswordData(taskID: .readNeedPassword,
                         cmdFlag: "53",
                         sucBlock: { returnData in
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let isOn = (result?["state"] as? String) == "01"
            let dic: [String: Any] = [
                "msg": "success",
                "code": "1",
                "result": ["isOn": isOn]
            ]
            sucBlock(dic)
        }, failedBlock: failedBlock)
    }

    // MARK: - AA08 Hall Sensor

    public static func bxt_readMagnetStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXTCentralManager.shared.peripheral()?.bxt_hallSensor else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXTCentralManager.shared.addReadTask(taskID: .readMagnetStatus,
                                               characteristic: characteristic,
                                               successBlock: sucBlock,
                                               failureBlock: failedBlock)
    }

    // MARK: - Private

    private static func readData(taskID: MKBXTOperationID,
                                 cmdFlag flag: String,
                                 sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ea00" + flag + "00"
        guard let characteristic = MKBXTCentralManager.shared.peripheral()?.bxt_custom else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXTCentralManager.shared.addTask(taskID: taskID,
                                           characteristic: characteristic,
                                           commandData: commandString,
                                           successBlock: sucBlock,
                                           failureBlock: failedBlock)
    }

    private static func readPasswordData(taskID: MKBXTOperationID,
                                         cmdFlag flag: String,
                                         sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let commandString = "ea00" + flag + "00"
        guard let characteristic = MKBXTCentralManager.shared.peripheral()?.bxt_password else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXTCentralManager.shared.addTask(taskID: taskID,
                                           characteristic: characteristic,
                                           commandData: commandString,
                                           successBlock: sucBlock,
                                           failureBlock: failedBlock)
    }

    private static func operationParamsErrorBlock(_ failedBlock: @escaping (Error) -> Void) {
        let error = NSError(domain: "com.moko.BLESDK",
                            code: 10001,
                            userInfo: ["errorInfo": "Params error"])
        failedBlock(error)
    }

    private static func operationCharacteristicErrorBlock(_ failedBlock: @escaping (Error) -> Void) {
        let error = NSError(domain: "com.moko.BXBCentralManager",
                            code: -999,
                            userInfo: ["errorInfo": "Characteristic error"])
        failedBlock(error)
    }
}
