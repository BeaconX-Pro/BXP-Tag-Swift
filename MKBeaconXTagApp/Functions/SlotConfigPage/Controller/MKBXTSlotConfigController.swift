import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTSlotConfigController: MKSwiftBaseViewController {
    public var slotIndex: Int = 0

    private let triggerOpenHeight: CGFloat = 280
    private let triggerCloseHeight: CGFloat = 50

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = UIColor(red: 242 / 255.0, green: 242 / 255.0, blue: 242 / 255.0, alpha: 1)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.tableHeaderView = headerView
        return tableView
    }()

    private lazy var headerView: MKBXTSlotFrameTypePickView = {
        let view = MKBXTSlotFrameTypePickView(frame: CGRect(x: 0, y: 20, width: MKScreen.width, height: 130))
        view.delegate = self
        return view
    }()

    private var section0List: [Any] = []
    private var section1List: [MKBXTSlotParamCellModel] = []
    private var section2List: [MKBXTSlotTriggerCellModel] = []
    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []
    private lazy var dataModel = MKBXTSlotConfigDataModel(slotIndex: slotIndex)

    deinit { NSLog("MKBXTSlotConfigController销毁") }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        view.bxt_registerInputDodger(originalY: view.frame.origin.y, shiftHeight: 50)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = false
    }

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.read(sucBlock: { [weak self] in
            guard let self else { return }
            MKSwiftHudManager.shared.hide()
            self.headerView.updateFrameType(self.dataModel.slotType)
            self.loadSectionDatas()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func saveDataToDevice() {
        if dataModel.slotType == .null {
            var allNull = true
            for (index, value) in dataModel.slotList.enumerated() {
                if index == slotIndex { continue }
                if value != "ff" {
                    allNull = false
                    break
                }
            }
            if allNull {
                let alertView = MKSwiftAlertView()
                alertView.addAction(MKSwiftAlertViewAction(title: "OK", handler: {}))
                alertView.showAlert(title: "Warning!",
                                    message: "*Please ensure that at lease 1 SLOT is enabled",
                                    notificationName: "mk_bxt_needDismissAlert")
                return
            }
        }

        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.config(sucBlock: { [weak self] in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func loadSection0Cell(_ row: Int) -> UITableViewCell {
        switch dataModel.slotType {
        case .uid:
            let cell = MKBXTSlotUIDCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[row] as? MKBXTSlotUIDCellModel
            cell.delegate = self
            return cell
        case .url:
            let cell = MKBXTSlotURLCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[row] as? MKBXTSlotURLCellModel
            cell.delegate = self
            return cell
        case .beacon:
            let cell = MKBXTSlotBeaconCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[row] as? MKBXTSlotBeaconCellModel
            cell.delegate = self
            return cell
        case .tagInfo:
            let cell = MKBXTSlotTagInfoCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[row] as? MKBXTSlotTagInfoCellModel
            cell.delegate = self
            return cell
        default:
            return MKSwiftBaseCell(style: .default, reuseIdentifier: "MKBXTSlotConfigControllerCell")
        }
    }

    private func loadSection1Cell(_ row: Int) -> UITableViewCell {
        guard dataModel.slotType != .null else {
            return MKSwiftBaseCell(style: .default, reuseIdentifier: "MKBXTSlotConfigControllerCell")
        }
        let cell = MKBXTSlotParamCell.initCellWithTableView(tableView)
        cell.dataModel = section1List[row]
        cell.delegate = self
        return cell
    }

    private func loadSection2Cell(_ row: Int) -> UITableViewCell {
        let cell = MKBXTSlotTriggerCell.initCellWithTableView(tableView)
        cell.dataModel = section2List[row]
        cell.delegate = self
        return cell
    }

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        headerList = (0..<3).map { _ in MKSwiftTableSectionLineHeaderModel() }
        tableView.reloadData()
    }

    private func loadSection0Datas() {
        section0List.removeAll()
        switch dataModel.slotType {
        case .uid:
            let model = MKBXTSlotUIDCellModel()
            model.namespaceID = dataModel.namespaceID
            model.instanceID = dataModel.instanceID
            section0List.append(model)
        case .url:
            let model = MKBXTSlotURLCellModel()
            model.urlType = dataModel.urlType
            model.urlContent = dataModel.urlContent
            section0List.append(model)
        case .beacon:
            let model = MKBXTSlotBeaconCellModel()
            model.major = dataModel.major
            model.minor = dataModel.minor
            model.uuid = dataModel.uuid
            section0List.append(model)
        case .tagInfo:
            let model = MKBXTSlotTagInfoCellModel()
            model.deviceName = dataModel.deviceName
            model.tagID = dataModel.tagID
            section0List.append(model)
        default:
            break
        }
    }

    private func loadSection1Datas() {
        section1List.removeAll()
        guard dataModel.slotType != .null else { return }
        let model = MKBXTSlotParamCellModel()
        model.cellType = dataModel.slotType
        model.interval = dataModel.advInterval
        model.advDuration = dataModel.advDuration
        model.standbyDuration = dataModel.standbyDuration
        model.rssi = dataModel.rssi
        model.txPower = dataModel.txPower
        section1List.append(model)
    }

    private func loadSection2Datas() {
        section2List.removeAll()
        let model = MKBXTSlotTriggerCellModel()
        model.isOn = dataModel.triggerIsOn
        model.triggerType = dataModel.triggerType
        model.motionStart = dataModel.motionStart
        model.motionStartInterval = dataModel.motionStartInterval
        model.motionStartStaticInterval = dataModel.motionStartStaticInterval
        model.motionStopStaticInterval = dataModel.motionStopStaticInterval
        model.magneticStart = dataModel.magneticStart
        model.magneticInterval = dataModel.magneticInterval
        model.enableTypeButton = !dataModel.hallStatus
        section2List.append(model)
    }

    private func loadSubViews() {
        defaultTitle = "SLOT\(slotIndex + 1)"
        rightButton.setImage(bxtImage("bxt_slotSaveIcon.png"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

extension MKBXTSlotConfigController: UITableViewDelegate, UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int { headerList.count }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return (dataModel.slotType == .tlm || dataModel.slotType == .null) ? 0 : section0List.count
        }
        if section == 1 {
            return dataModel.slotType == .null ? 0 : section1List.count
        }
        if section == 2 {
            return dataModel.slotType == .null ? 0 : section2List.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 && indexPath.row == 0 {
            switch dataModel.slotType {
            case .uid: return 120
            case .url: return 100
            case .beacon: return 160
            case .tagInfo: return 120
            default: return 0
            }
        }
        if indexPath.section == 1 && indexPath.row == 0 {
            if dataModel.slotType == .tlm { return 200 }
            if dataModel.slotType == .uid || dataModel.slotType == .url ||
                dataModel.slotType == .beacon || dataModel.slotType == .tagInfo { return 260 }
            return 0
        }
        if indexPath.section == 2 && indexPath.row == 0 {
            if dataModel.slotType == .null { return 0 }
            return dataModel.triggerIsOn ? triggerOpenHeight : triggerCloseHeight
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat { 10 }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        header.headerModel = headerList[section]
        return header
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 { return loadSection0Cell(indexPath.row) }
        if indexPath.section == 1 { return loadSection1Cell(indexPath.row) }
        return loadSection2Cell(indexPath.row)
    }
}

extension MKBXTSlotConfigController: @MainActor MKBXTSlotFrameTypePickViewDelegate {
    public func bxt_slotFrameTypeChanged(_ frameType: MKBXTSlotType) {
        dataModel.slotType = frameType
        loadSectionDatas()
    }
}

extension MKBXTSlotConfigController: @MainActor MKBXTSlotBeaconCellDelegate, @MainActor MKBXTSlotTagInfoCellDelegate,
                                      @MainActor MKBXTSlotUIDCellDelegate, @MainActor MKBXTSlotURLCellDelegate,
                                      @MainActor MKBXTSlotParamCellDelegate, @MainActor MKBXTSlotTriggerCellDelegate {
    public func bxt_advContent_majorChanged(_ major: String) { dataModel.major = major }
    public func bxt_advContent_minorChanged(_ minor: String) { dataModel.minor = minor }
    public func bxt_advContent_uuidChanged(_ uuid: String) { dataModel.uuid = uuid }
    public func bxt_advContent_tagInfo_deviceNameChanged(_ text: String) { dataModel.deviceName = text }
    public func bxt_advContent_tagInfo_tagIDChanged(_ text: String) { dataModel.tagID = text }
    public func bxt_advContent_namespaceIDChanged(_ text: String) { dataModel.namespaceID = text }
    public func bxt_advContent_instanceIDChanged(_ text: String) { dataModel.instanceID = text }
    public func bxt_advContent_urlTypeChanged(_ urlType: Int) { dataModel.urlType = urlType }
    public func bxt_advContent_urlContentChanged(_ content: String) { dataModel.urlContent = content }
    public func bxt_slotParam_advIntervalChanged(_ interval: String) { dataModel.advInterval = interval }
    public func bxt_slotParam_advDurationChanged(_ duration: String) { dataModel.advDuration = duration }
    public func bxt_slotParam_standbyDurationChanged(_ duration: String) { dataModel.standbyDuration = duration }
    public func bxt_slotParam_rssiChanged(_ rssi: Int) { dataModel.rssi = rssi }
    public func bxt_slotParam_txPowerChanged(_ txPower: Int) { dataModel.txPower = txPower }

    public func bxt_trigger_statusChanged(_ isOn: Bool) {
        dataModel.triggerIsOn = isOn
        tableView.reloadSections(IndexSet(integer: 2), with: .none)
    }
    public func bxt_trigger_triggerTypeChanged(_ triggerType: Int) { dataModel.triggerType = triggerType }
    public func bxt_trigger_motion_startStatusChanged(_ start: Bool) { dataModel.motionStart = start }
    public func bxt_trigger_motion_startIntervalChanged(_ startInterval: String) {
        dataModel.motionStartInterval = startInterval
    }
    public func bxt_trigger_motion_startStaticIntervalChanged(_ staticInterval: String) {
        dataModel.motionStartStaticInterval = staticInterval
    }
    public func bxt_trigger_motion_stopStaticIntervalChanged(_ staticInterval: String) {
        dataModel.motionStopStaticInterval = staticInterval
    }
    public func bxt_trigger_magnetic_startStatusChanged(_ start: Bool) { dataModel.magneticStart = start }
    public func bxt_trigger_magnetic_startIntervalChanged(_ startInterval: String) {
        dataModel.magneticInterval = startInterval
    }
}
