import Foundation
@preconcurrency import CoreBluetooth

final class MKBXTAtomicBool: @unchecked Sendable {
    private let lock = NSLock()
    private var storedValue = false

    var value: Bool {
        get {
            lock.lock()
            defer { lock.unlock() }
            return storedValue
        }
        set {
            lock.lock()
            storedValue = newValue
            lock.unlock()
        }
    }
}

public let kBXTOtaServerUUIDString = "1d14d6ee-fd63-4fa1-bfa4-8f47b42119f0"
public let kBXTOtaControlUUIDString = "f7bf3564-fb6d-4e53-88a4-5e37e0326063"
public let kBXTOtaDataUUIDString = "984227f3-34fc-4045-a5d0-2c581f81a153"

public enum MKBXTCentralConnectStatus: Int, Sendable {
    case unknown = 0
    case connecting = 1
    case connected = 2
    case connectedFailed = 3
    case disconnect = 4
}

public enum MKBXTCentralManagerStatus: Int, Sendable {
    case unable = 0
    case enable = 1
}

public enum MKBXTThreeAxisDataRate: Int, Sendable, CaseIterable {
    case hz1 = 0
    case hz10 = 1
    case hz25 = 2
    case hz50 = 3
    case hz100 = 4
}

public enum MKBXTThreeAxisDataAG: Int, Sendable, CaseIterable {
    case g2 = 0
    case g4 = 1
    case g8 = 2
    case g16 = 3
}

public enum MKBXTTxPower: Int, Sendable, CaseIterable {
    case neg20dBm = 0
    case neg16dBm = 1
    case neg12dBm = 2
    case neg8dBm = 3
    case neg4dBm = 4
    case dBm0 = 5
    case dBm3 = 6
    case dBm4 = 7
    case dBm6 = 8
}

public enum MKBXTURLHeaderType: Int, Sendable, CaseIterable {
    case httpWWW = 0
    case httpsWWW = 1
    case http = 2
    case https = 3
}

public protocol MKBXTCentralManagerScanDelegate: AnyObject {
    func mk_bxt_receiveBeacon(_ beaconList: [MKBXTBaseBeacon])
    func mk_bxt_startScan()
    func mk_bxt_stopScan()
}

public extension MKBXTCentralManagerScanDelegate {
    func mk_bxt_startScan() {}
    func mk_bxt_stopScan() {}
}
