import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBeaconXCustomUI

public final class MKBXTScanInfoCellModel: NSObject {
    public var advertiseList: [MKSwiftBXScanBaseModel] = []
    public var rssi: String = ""
    public var connectEnable: Bool = false
    public var identifier: String = ""
    public var peripheral: CBPeripheral?
    public var deviceName: String = ""
    public var battery: String = ""
    public var macAddress: String = ""
    public var tagID: String = ""
    public var displayTime: String = ""
    public var lastScanDate: TimeInterval = 0

    public override init() {
        super.init()
    }
}
