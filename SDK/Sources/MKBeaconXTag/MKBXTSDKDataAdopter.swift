import Foundation
import MKSwiftBleModule

public enum MKBXTSDKDataAdopter {
    public static func getUrlscheme(_ hexChar: CChar) -> String {
        switch hexChar {
        case 0x00: return "http://www."
        case 0x01: return "https://www."
        case 0x02: return "http://"
        case 0x03: return "https://"
        default: return ""
        }
    }

    public static func getEncodedString(_ hexChar: CChar) -> String {
        switch hexChar {
        case 0x00: return ".com/"
        case 0x01: return ".org/"
        case 0x02: return ".edu/"
        case 0x03: return ".net/"
        case 0x04: return ".info/"
        case 0x05: return ".biz/"
        case 0x06: return ".gov/"
        case 0x07: return ".com"
        case 0x08: return ".org"
        case 0x09: return ".edu"
        case 0x0a: return ".net"
        case 0x0b: return ".info"
        case 0x0c: return ".biz"
        case 0x0d: return ".gov"
        default: return String(format: "%c", hexChar)
        }
    }

    public static func fetchThreeAxisDataRate(_ dataRate: MKBXTThreeAxisDataRate) -> String {
        switch dataRate {
        case .hz1: return "00"
        case .hz10: return "01"
        case .hz25: return "02"
        case .hz50: return "03"
        case .hz100: return "04"
        }
    }

    public static func fetchThreeAxisDataAG(_ ag: MKBXTThreeAxisDataAG) -> String {
        switch ag {
        case .g2: return "00"
        case .g4: return "01"
        case .g8: return "02"
        case .g16: return "03"
        }
    }

    public static func fetchTxPower(_ txPower: MKBXTTxPower) -> String {
        switch txPower {
        case .dBm6: return "06"
        case .dBm4: return "04"
        case .dBm3: return "03"
        case .dBm0: return "00"
        case .neg4dBm: return "fc"
        case .neg8dBm: return "f8"
        case .neg12dBm: return "f4"
        case .neg16dBm: return "f0"
        case .neg20dBm: return "ec"
        }
    }

    public static func fetchTxPowerValueString(_ content: String) -> String {
        switch content {
        case "06": return "6dBm"
        case "04": return "4dBm"
        case "03": return "3dBm"
        case "00": return "0dBm"
        case "fc": return "-4dBm"
        case "f8": return "-8dBm"
        case "f4": return "-12dBm"
        case "f0": return "-16dBm"
        case "ec": return "-20dBm"
        default: return "0dBm"
        }
    }

    public static func parseSlotData(_ content: String, advData: Data) -> [String: Any] {
        guard content.count >= 4, advData.count >= 6 else { return [:] }
        let slotIndex = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
            content, range: NSRange(location: 0, length: 2)
        )
        let slotType = content.bleSubstring(from: 2, length: 2)

        if slotType.uppercased() == "FF" {
            return ["slotIndex": slotIndex, "slotType": slotType]
        }
        if slotType == "00", content.count == 36 {
            return [
                "slotIndex": slotIndex,
                "slotType": slotType,
                "namespaceID": content.bleSubstring(from: 4, length: 20),
                "instanceID": content.bleSubstring(from: 24, length: 12)
            ]
        }
        if slotType == "10", content.count > 8 {
            let urlType = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 4, length: 2)
            )
            let subData = advData.subdata(in: 7..<advData.count)
            var urlContent = ""
            for byte in subData {
                urlContent += getEncodedString(CChar(bitPattern: byte))
            }
            return [
                "slotIndex": slotIndex,
                "slotType": slotType,
                "urlType": urlType,
                "urlContent": urlContent,
                "advData": advData
            ]
        }
        if slotType == "20" {
            return ["slotIndex": slotIndex, "slotType": slotType]
        }
        if slotType == "50", content.count == 44 {
            let major = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 4, length: 4)
            )
            let minor = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 8, length: 4)
            )
            return [
                "slotIndex": slotIndex,
                "slotType": slotType,
                "major": major,
                "minor": minor,
                "uuid": content.bleSubstring(from: 12, length: 32)
            ]
        }
        if slotType == "80", content.count > 3 {
            let nameLen = MKSwiftBleSDKAdopter.getDecimalWithHex(
                content, range: NSRange(location: 4, length: 2)
            )
            let nameData = advData.subdata(in: 7..<(7 + nameLen))
            let deviceName = String(data: nameData, encoding: .utf8) ?? ""
            _ = MKSwiftBleSDKAdopter.getDecimalWithHex(
                content, range: NSRange(location: 6 + 2 * nameLen, length: 2)
            )
            let tagID = content.bleSubstring(
                from: 6 + 2 * nameLen + 2,
                length: content.count - (6 + 2 * nameLen + 2)
            )
            return [
                "slotIndex": slotIndex,
                "slotType": slotType,
                "deviceName": deviceName,
                "tagID": tagID
            ]
        }
        return [:]
    }

    public static func parseSlotTriggerParam(_ content: String) -> [String: Any] {
        guard !content.isEmpty, content.count >= 4 else { return [:] }
        let slotIndex = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
            content, range: NSRange(location: 0, length: 2)
        )
        let triggerType = content.bleSubstring(from: 2, length: 2)

        if triggerType == "00" {
            return ["slotIndex": slotIndex, "triggerType": triggerType]
        }
        if triggerType == "05", content.count == 14 {
            let start = content.bleSubstring(from: 4, length: 2) == "01"
            let advInterval = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 6, length: 4)
            )
            let staticInterval = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 10, length: 4)
            )
            return [
                "slotIndex": slotIndex,
                "triggerType": triggerType,
                "start": start,
                "advInterval": advInterval,
                "staticInterval": staticInterval
            ]
        }
        if triggerType == "06", content.count == 10 {
            let start = content.bleSubstring(from: 4, length: 2) == "01"
            let advInterval = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 6, length: 4)
            )
            return [
                "slotIndex": slotIndex,
                "triggerType": triggerType,
                "start": start,
                "advInterval": advInterval
            ]
        }
        return [:]
    }

    public static func fetchUrlString(_ urlType: MKBXTURLHeaderType, urlContent: String) -> String {
        guard !urlContent.isEmpty else { return "" }
        let header: String
        switch urlType {
        case .httpWWW: header = "http://www."
        case .httpsWWW: header = "https://www."
        case .http: header = "http://"
        case .https: header = "https://"
        }

        let url = header + urlContent
        if regularUrl(url) {
            return fetchUrlTypeString(urlType) + getUrlIllegalContent(urlContent)
        }
        guard urlContent.utf16.count <= 17, urlContent.utf16.count >= 2 else { return "" }
        return fetchUrlTypeString(urlType) + asciiHexString(urlContent)
    }

    private static func fetchUrlTypeString(_ urlType: MKBXTURLHeaderType) -> String {
        switch urlType {
        case .httpWWW: return "00"
        case .httpsWWW: return "01"
        case .http: return "03"
        case .https: return "04"
        }
    }

    private static func getUrlIllegalContent(_ urlContent: String) -> String {
        guard !urlContent.isEmpty else { return "" }
        let tempList = urlContent.components(separatedBy: ".")
        guard !tempList.isEmpty else { return "" }

        var content = ""
        let expansion = getExpansionHex("." + (tempList.last ?? ""))
        if expansion.isEmpty {
            guard urlContent.utf16.count <= 17, urlContent.utf16.count >= 2 else { return "" }
            content = asciiHexString(urlContent)
        } else {
            var tempString = ""
            for index in 0..<(tempList.count - 1) {
                tempString += ".\(tempList[index])"
            }
            tempString = String(tempString.dropFirst())
            guard tempString.utf16.count <= 16, tempString.utf16.count >= 1 else { return "" }
            content = asciiHexString(tempString) + expansion
        }
        return content
    }

    private static func regularUrl(_ url: String) -> Bool {
        guard !url.isEmpty else { return false }
        let predicate = NSPredicate(format: "SELF MATCHES %@", "[a-zA-z]+://[^\\s]*")
        return predicate.evaluate(with: url)
    }

    private static func getExpansionHex(_ expansion: String) -> String {
        guard !expansion.isEmpty else { return "" }
        switch expansion {
        case ".com/": return "00"
        case ".org/": return "01"
        case ".edu/": return "02"
        case ".net/": return "03"
        case ".info/": return "04"
        case ".biz/": return "05"
        case ".gov/": return "06"
        case ".com": return "07"
        case ".org": return "08"
        case ".edu": return "09"
        case ".net": return "0a"
        case ".info": return "0b"
        case ".biz": return "0c"
        case ".gov": return "0d"
        default: return ""
        }
    }

    private static func asciiHexString(_ content: String) -> String {
        var result = ""
        for codeUnit in content.utf16 {
            result += String(format: "%1lx", UInt(codeUnit))
        }
        return result
    }
}
