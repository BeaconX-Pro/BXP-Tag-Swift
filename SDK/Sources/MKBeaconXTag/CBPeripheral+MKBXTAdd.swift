import Foundation
@preconcurrency import CoreBluetooth
import ObjectiveC

private nonisolated(unsafe) var bxtManufacturerKey: UInt8 = 0
private nonisolated(unsafe) var bxtDeviceModelKey: UInt8 = 0
private nonisolated(unsafe) var bxtProductDateKey: UInt8 = 0
private nonisolated(unsafe) var bxtHardwareKey: UInt8 = 0
private nonisolated(unsafe) var bxtSoftwareKey: UInt8 = 0
private nonisolated(unsafe) var bxtFirmwareKey: UInt8 = 0
private nonisolated(unsafe) var bxtCustomKey: UInt8 = 0
private nonisolated(unsafe) var bxtDisconnectTypeKey: UInt8 = 0
private nonisolated(unsafe) var bxtThreeSensorKey: UInt8 = 0
private nonisolated(unsafe) var bxtPasswordKey: UInt8 = 0
private nonisolated(unsafe) var bxtHallSensorKey: UInt8 = 0
private nonisolated(unsafe) var bxtOtaControlKey: UInt8 = 0
private nonisolated(unsafe) var bxtOtaDataKey: UInt8 = 0
private nonisolated(unsafe) var bxtPasswordNotifySuccessKey: UInt8 = 0
private nonisolated(unsafe) var bxtDisconnectTypeNotifySuccessKey: UInt8 = 0
private nonisolated(unsafe) var bxtCustomNotifySuccessKey: UInt8 = 0

public extension CBPeripheral {
    var bxt_manufacturer: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxtManufacturerKey) as? CBCharacteristic
    }

    var bxt_deviceModel: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxtDeviceModelKey) as? CBCharacteristic
    }

    var bxt_productDate: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxtProductDateKey) as? CBCharacteristic
    }

    var bxt_hardware: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxtHardwareKey) as? CBCharacteristic
    }

    var bxt_software: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxtSoftwareKey) as? CBCharacteristic
    }

    var bxt_firmware: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxtFirmwareKey) as? CBCharacteristic
    }

    var bxt_custom: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxtCustomKey) as? CBCharacteristic
    }

    var bxt_disconnectType: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxtDisconnectTypeKey) as? CBCharacteristic
    }

    var bxt_threeSensor: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxtThreeSensorKey) as? CBCharacteristic
    }

    var bxt_password: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxtPasswordKey) as? CBCharacteristic
    }

    var bxt_hallSensor: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxtHallSensorKey) as? CBCharacteristic
    }

    var bxt_otaControl: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxtOtaControlKey) as? CBCharacteristic
    }

    var bxt_otaData: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxtOtaDataKey) as? CBCharacteristic
    }

    func bxt_updateCharacterWithService(_ service: CBService) {
        let characteristicList = service.characteristics ?? []
        if service.uuid == CBUUID(string: "180A") {
            for characteristic in characteristicList {
                switch characteristic.uuid.uuidString.uppercased() {
                case "2A24":
                    objc_setAssociatedObject(self, &bxtDeviceModelKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case "2A25":
                    objc_setAssociatedObject(self, &bxtProductDateKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case "2A26":
                    objc_setAssociatedObject(self, &bxtFirmwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case "2A27":
                    objc_setAssociatedObject(self, &bxtHardwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case "2A28":
                    objc_setAssociatedObject(self, &bxtSoftwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case "2A29":
                    objc_setAssociatedObject(self, &bxtManufacturerKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }

        if service.uuid == CBUUID(string: "AA00") {
            for characteristic in characteristicList {
                switch characteristic.uuid.uuidString.uppercased() {
                case "AA01":
                    objc_setAssociatedObject(self, &bxtCustomKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case "AA02":
                    objc_setAssociatedObject(self, &bxtDisconnectTypeKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case "AA06":
                    objc_setAssociatedObject(self, &bxtThreeSensorKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case "AA07":
                    setNotifyValue(true, for: characteristic)
                    objc_setAssociatedObject(self, &bxtPasswordKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case "AA08":
                    objc_setAssociatedObject(self, &bxtHallSensorKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }

        if service.uuid == CBUUID(string: kBXTOtaServerUUIDString) {
            for characteristic in characteristicList {
                if characteristic.uuid == CBUUID(string: kBXTOtaControlUUIDString) {
                    objc_setAssociatedObject(self, &bxtOtaControlKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                } else if characteristic.uuid == CBUUID(string: kBXTOtaDataUUIDString) {
                    objc_setAssociatedObject(self, &bxtOtaDataKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                }
            }
        }
    }

    func bxt_updateCurrentNotifySuccess(_ characteristic: CBCharacteristic) {
        switch characteristic.uuid.uuidString.uppercased() {
        case "AA01":
            objc_setAssociatedObject(self, &bxtCustomNotifySuccessKey, NSNumber(value: true), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case "AA02":
            objc_setAssociatedObject(self, &bxtDisconnectTypeNotifySuccessKey, NSNumber(value: true), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case "AA07":
            objc_setAssociatedObject(self, &bxtPasswordNotifySuccessKey, NSNumber(value: true), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        default:
            break
        }
    }

    func bxt_connectSuccess() -> Bool {
        let customSuccess = (objc_getAssociatedObject(self, &bxtCustomNotifySuccessKey) as? NSNumber)?.boolValue ?? false
        let passwordSuccess = (objc_getAssociatedObject(self, &bxtPasswordNotifySuccessKey) as? NSNumber)?.boolValue ?? false
        let disconnectSuccess = (objc_getAssociatedObject(self, &bxtDisconnectTypeNotifySuccessKey) as? NSNumber)?.boolValue ?? false
        guard customSuccess, passwordSuccess, disconnectSuccess else { return false }
        guard bxt_manufacturer != nil,
              bxt_deviceModel != nil,
              bxt_hardware != nil,
              bxt_software != nil,
              bxt_firmware != nil,
              bxt_productDate != nil else { return false }
        guard bxt_password != nil,
              bxt_disconnectType != nil,
              bxt_custom != nil,
              bxt_hallSensor != nil,
              bxt_threeSensor != nil else { return false }
        return true
    }

    func bxt_setNil() {
        objc_setAssociatedObject(self, &bxtManufacturerKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxtDeviceModelKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxtProductDateKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxtHardwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxtSoftwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxtFirmwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxtPasswordKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxtDisconnectTypeKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxtCustomKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxtThreeSensorKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxtHallSensorKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxtOtaControlKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxtOtaDataKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxtPasswordNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxtDisconnectTypeNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxtCustomNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}
