import Foundation

public enum MKBXTSlotType: Int, Sendable, CaseIterable {
    case tlm = 0
    case uid = 1
    case url = 2
    case beacon = 3
    case tagInfo = 4
    case null = 5
}
