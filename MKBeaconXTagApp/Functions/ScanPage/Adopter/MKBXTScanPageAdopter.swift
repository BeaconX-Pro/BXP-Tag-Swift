import Foundation
import UIKit
import MKSwiftBeaconXCustomUI

public enum MKBXTScanPageAdopter {
    public static func parseBeaconDatas(_ beacon: MKBXTBaseBeacon) -> MKSwiftBXScanBaseModel? {
        if let tempModel = beacon as? MKBXTiBeacon {
            let cellModel = MKSwiftBXScanBeaconCellModel()
            cellModel.rssi = "\(tempModel.rssi.intValue)"
            cellModel.rssi1M = "\(tempModel.rssi1M.intValue)"
            cellModel.txPower = "\(tempModel.txPower.intValue)"
            cellModel.interval = tempModel.interval
            cellModel.major = tempModel.major
            cellModel.minor = tempModel.minor
            cellModel.uuid = tempModel.uuid.lowercased()
            return cellModel
        }
        if let tempModel = beacon as? MKBXTTLMBeacon {
            let cellModel = MKSwiftBXScanTLMCellModel()
            cellModel.version = "\(tempModel.version)"
            cellModel.mvPerbit = "\(tempModel.mvPerbit)"
            cellModel.temperature = "\(tempModel.temperature)"
            cellModel.advertiseCount = "\(tempModel.advertiseCount)"
            cellModel.deciSecondsSinceBoot = "\(tempModel.deciSecondsSinceBoot)"
            return cellModel
        }
        if let tempModel = beacon as? MKBXTUIDBeacon {
            let cellModel = MKSwiftBXScanUIDCellModel()
            cellModel.txPower = "\(tempModel.txPower.intValue)"
            cellModel.namespaceId = tempModel.namespaceId
            cellModel.instanceId = tempModel.instanceId
            return cellModel
        }
        if let tempModel = beacon as? MKBXTURLBeacon {
            let cellModel = MKSwiftBXScanURLCellModel()
            cellModel.txPower = "\(tempModel.txPower.intValue)"
            cellModel.shortUrl = tempModel.shortUrl
            return cellModel
        }
        if let tempModel = beacon as? MKBXTTagInfoBeacon {
            let cellModel = MKBXTScanTagInfoCellModel()
            cellModel.magneticStatus = tempModel.magnetStatus
            cellModel.magneticCount = tempModel.hallSensorCount
            cellModel.triaxialSensor = tempModel.triaxialSensor
            cellModel.motionStatus = tempModel.moved
            cellModel.motionCount = tempModel.movedCount
            cellModel.xData = tempModel.xData
            cellModel.yData = tempModel.yData
            cellModel.zData = tempModel.zData
            return cellModel
        }
        return nil
    }

    public static func parseBaseBeaconToInfoModel(_ beacon: MKBXTBaseBeacon) -> MKBXTScanInfoCellModel {
        let deviceModel = MKBXTScanInfoCellModel()
        deviceModel.identifier = beacon.peripheral?.identifier.uuidString ?? ""
        deviceModel.rssi = "\(beacon.rssi.intValue)"
        deviceModel.deviceName = beacon.deviceName ?? ""
        deviceModel.displayTime = "N/A"
        deviceModel.lastScanDate = Date().timeIntervalSince1970 * 1000
        deviceModel.connectEnable = beacon.connectEnable
        deviceModel.peripheral = beacon.peripheral

        if beacon.frameType == .tagInfo, let tempInfoModel = beacon as? MKBXTTagInfoBeacon {
            deviceModel.battery = tempInfoModel.battery
            deviceModel.tagID = tempInfoModel.tagID
        } else if beacon.frameType == .productionTest,
                  let tempModel = beacon as? MKBXTProductionTestBeacon {
            deviceModel.battery = tempModel.battery
            deviceModel.macAddress = tempModel.macAddress
        }

        guard let obj = parseBeaconDatas(beacon) else {
            return deviceModel
        }
        obj.advertiseData = beacon.advertiseData
        obj.index = 0
        obj.frameIndex = fetchFrameIndex(obj)
        deviceModel.advertiseList.append(obj)
        return deviceModel
    }

    public static func updateInfoCellModel(_ exsitModel: MKBXTScanInfoCellModel,
                                           beaconData beacon: MKBXTBaseBeacon) {
        exsitModel.connectEnable = beacon.connectEnable
        exsitModel.peripheral = beacon.peripheral
        exsitModel.rssi = "\(beacon.rssi.intValue)"
        if exsitModel.lastScanDate > 0 {
            let space = Date().timeIntervalSince1970 * 1000 - exsitModel.lastScanDate
            if space > 10 {
                exsitModel.displayTime = "<->\(Int(space))ms"
                exsitModel.lastScanDate = Date().timeIntervalSince1970 * 1000
            }
        }

        if beacon.frameType == .tagInfo, let tempInfoModel = beacon as? MKBXTTagInfoBeacon {
            exsitModel.battery = tempInfoModel.battery
            exsitModel.tagID = tempInfoModel.tagID
            exsitModel.deviceName = tempInfoModel.deviceName ?? ""
        } else if beacon.frameType == .productionTest,
                  let tempModel = beacon as? MKBXTProductionTestBeacon {
            exsitModel.battery = tempModel.battery
            exsitModel.macAddress = tempModel.macAddress
        }

        guard let tempModel = parseBeaconDatas(beacon) else { return }
        tempModel.advertiseData = beacon.advertiseData
        tempModel.frameIndex = fetchFrameIndex(tempModel)

        for model in exsitModel.advertiseList {
            if let newData = tempModel.advertiseData,
               let oldData = model.advertiseData,
               oldData == newData {
                return
            }
            if type(of: tempModel) == type(of: model),
               model is MKSwiftBXScanTLMCellModel || model is MKBXTScanTagInfoCellModel {
                tempModel.index = model.index
                exsitModel.advertiseList[model.index] = tempModel
                return
            }
        }

        exsitModel.advertiseList.append(tempModel)
        tempModel.index = exsitModel.advertiseList.count - 1
        let sortedArray = exsitModel.advertiseList.sorted { $0.frameIndex < $1.frameIndex }
        exsitModel.advertiseList.removeAll()
        for (index, model) in sortedArray.enumerated() {
            model.index = index
            exsitModel.advertiseList.append(model)
        }
    }

    @MainActor
    public static func loadCellWithTableView(_ tableView: UITableView,
                                             dataModel: MKSwiftBXScanBaseModel) -> UITableViewCell {
        if let model = dataModel as? MKSwiftBXScanUIDCellModel {
            let cell = MKSwiftBXScanUIDCell.initCell(with: tableView)
            cell.dataModel = model
            return cell
        }
        if let model = dataModel as? MKSwiftBXScanURLCellModel {
            let cell = MKSwiftBXScanURLCell.initCell(with: tableView)
            cell.dataModel = model
            return cell
        }
        if let model = dataModel as? MKSwiftBXScanTLMCellModel {
            let cell = MKSwiftBXScanTLMCell.initCell(with: tableView)
            cell.dataModel = model
            return cell
        }
        if let model = dataModel as? MKSwiftBXScanBeaconCellModel {
            let cell = MKSwiftBXScanBeaconCell.initCell(with: tableView)
            cell.dataModel = model
            return cell
        }
        if let model = dataModel as? MKBXTScanTagInfoCellModel {
            let cell = MKBXTScanTagInfoCell.initCellWithTableView(tableView)
            cell.dataModel = model
            return cell
        }
        return UITableViewCell(style: .default, reuseIdentifier: "MKBXTScanPageAdopterIdenty")
    }

    @MainActor
    public static func loadCellHeightWithDataModel(_ dataModel: MKSwiftBXScanBaseModel) -> CGFloat {
        if dataModel is MKSwiftBXScanUIDCellModel { return 85 }
        if dataModel is MKSwiftBXScanURLCellModel { return 70 }
        if dataModel is MKSwiftBXScanTLMCellModel { return 110 }
        if let model = dataModel as? MKSwiftBXScanBeaconCellModel {
            return MKSwiftBXScanBeaconCell.getCellHeight(with: model.uuid)
        }
        if dataModel is MKBXTScanTagInfoCellModel { return 140 }
        return 0
    }

    public static func fetchFrameIndex(_ dataModel: MKSwiftBXScanBaseModel) -> Int {
        if dataModel is MKSwiftBXScanUIDCellModel { return 0 }
        if dataModel is MKSwiftBXScanURLCellModel { return 1 }
        if dataModel is MKSwiftBXScanTLMCellModel { return 2 }
        if dataModel is MKSwiftBXScanBeaconCellModel { return 3 }
        if dataModel is MKBXTScanTagInfoCellModel { return 4 }
        return 5
    }
}
