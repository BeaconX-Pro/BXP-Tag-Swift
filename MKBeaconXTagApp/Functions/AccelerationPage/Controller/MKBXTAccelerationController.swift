import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTAccelerationController: MKSwiftBaseViewController {
    private lazy var headerView: MKBXTAccelerationHeaderView = {
        let headerView = MKBXTAccelerationHeaderView(frame: CGRect(x: 0, y: 0,
                                                                    width: MKScreen.width,
                                                                    height: 165))
        headerView.delegate = self
        return headerView
    }()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = UIColor(red: 242 / 255.0, green: 242 / 255.0, blue: 242 / 255.0, alpha: 1)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.tableHeaderView = headerView
        tableView.separatorStyle = .none
        return tableView
    }()

    private var section0List: [MKBXTAccelerationParamsCellModel] = []
    private var section1List: [MKSwiftSettingTextCellModel] = []
    private let dataModel = MKBXTAccelerationModel()
    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    deinit {
        NSLog("MKBXTAccelerationController销毁")
        MKBXTCentralManager.shared.notifyThreeAxisData(false)
        NotificationCenter.default.removeObserver(self)
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        view.bxt_registerInputDodger(originalY: view.frame.origin.y, shiftHeight: 50)
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(receiveAxisDatas(_:)),
                                               name: .mk_bxt_receiveThreeAxisData,
                                               object: nil)
    }

    public override func rightButtonMethod() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.config(sucBlock: { [weak self] in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.read(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionDatas()
            self.headerView.updateTriggerCount(self.dataModel.triggerCount)
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        headerList = (0..<2).map { _ in MKSwiftTableSectionLineHeaderModel() }
        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKBXTAccelerationParamsCellModel()
        cellModel.threeAccType = dataModel.threeAccType
        cellModel.scale = dataModel.scale
        cellModel.samplingRate = dataModel.samplingRate
        cellModel.threshold = dataModel.threshold
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftSettingTextCellModel()
        cellModel.leftMsg = "Static heartbeat"
        section1List.append(cellModel)
    }

    private func loadSubViews() {
        defaultTitle = "3-axis accelerometer"
        rightButton.setImage(bxtImage("bxt_slotSaveIcon.png"), for: .normal)
        view.backgroundColor = UIColor(red: 242 / 255.0, green: 242 / 255.0, blue: 242 / 255.0, alpha: 1)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.equalTo(5)
            make.right.equalTo(-5)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }

    @objc private func receiveAxisDatas(_ note: Notification) {
        guard let dictionary = note.userInfo as? [String: Any] else { return }
        headerView.updateDataWithXData(dictionary["xData"] as? String ?? "",
                                        yData: dictionary["yData"] as? String ?? "",
                                        zData: dictionary["zData"] as? String ?? "")
    }
}

extension MKBXTAccelerationController: UITableViewDelegate, UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return section0List.count }
        if section == 1 { return section1List.count }
        return 0
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 { return 160 }
        if indexPath.section == 1 { return 44 }
        return 0
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        20
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKBXTAccelerationParamsCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftSettingTextCell.initCellWithTableView(tableView)
        cell.dataModel = section1List[indexPath.row]
        return cell
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 1 && indexPath.row == 0 {
            let controller = MKBXTStaticHeartbeatController()
            navigationController?.pushViewController(controller, animated: true)
        }
    }
}

extension MKBXTAccelerationController: @MainActor MKBXTAccelerationHeaderViewDelegate {
    public func bxt_updateThreeAxisNotifyStatus(_ notify: Bool) {
        MKBXTCentralManager.shared.notifyThreeAxisData(notify)
    }

    public func bxt_clearMotionTriggerCountButtonPressed() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKBXTInterface.bxt_clearMotionTriggerCount(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.dataModel.triggerCount = "0"
            self.headerView.updateTriggerCount(self.dataModel.triggerCount)
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }
}

extension MKBXTAccelerationController: @MainActor MKBXTAccelerationParamsCellDelegate {
    public func bxt_accelerationParamsScaleChanged(_ scale: Int) {
        dataModel.scale = scale
        section0List[0].scale = scale
    }

    public func bxt_accelerationParamsSamplingRateChanged(_ samplingRate: Int) {
        dataModel.samplingRate = samplingRate
        section0List[0].samplingRate = samplingRate
    }

    public func bxt_accelerationMotionThresholdChanged(_ threshold: String) {
        dataModel.threshold = threshold
        section0List[0].threshold = threshold
    }
}
