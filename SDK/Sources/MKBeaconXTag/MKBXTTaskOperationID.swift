import Foundation

public enum MKBXTOperationID: Int, Sendable {
    case defaultTask = 0

    case readDeviceModel = 1
    case readProductDate = 2
    case readFirmware = 3
    case readHardware = 4
    case readSoftware = 5
    case readManufacturer = 6
    case readDeviceType = 7

    case readMacAddress = 8
    case readThreeAxisDataParams = 9
    case readSlotParams = 10
    case readSlotData = 11
    case readSlotTriggerParams = 12
    case readConnectable = 13
    case readPowerOffByHallSensor = 14
    case readScanResponsePacket = 15
    case readSlotDataType = 16
    case readTriggerLEDIndicatorStatus = 17
    case readBatteryVoltage = 18
    case readMotionTriggerCount = 19
    case readHallTriggerCount = 20
    case readSensorStatus = 21
    case readThreeAxisSensorType = 22
    case readStaticHeartbeat = 23
    case readBatteryMode = 24

    case readNeedPassword = 25
    case readMagnetStatus = 26

    case configThreeAxisDataParams = 27
    case configSlotParam = 28
    case configSlotData = 29
    case configSlotTriggerParams = 30
    case configConnectable = 31
    case powerOff = 32
    case factoryReset = 33
    case configPowerOffByHallSensor = 34
    case configScanResponsePacket = 35
    case configTriggerLEDIndicatorStatus = 36
    case clearMotionTriggerCount = 37
    case clearHallTriggerCount = 38
    case configRemoteReminderLEDNotiParams = 39
    case configStaticHeartbeat = 40
    case resetBattery = 41

    case connectPassword = 42
    case configConnectPassword = 43
    case configPasswordVerification = 44
}
