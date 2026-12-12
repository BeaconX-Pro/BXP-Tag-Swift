import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTHallSensorController: MKSwiftBaseViewController {
    private lazy var headerView: MKBXTHallSensorHeaderView = {
        let headerView = MKBXTHallSensorHeaderView(frame: CGRect(x: 0, y: 0,
                                                                  width: MKScreen.width,
                                                                  height: 100))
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

    private var dataList: [MKBXTHallSensorStatusCellModel] = []
    private let dataModel = MKBXTHallSensorModel()

    deinit {
        NSLog("MKBXTHallSensorController销毁")
        MKBXTCentralManager.shared.notifyHallSensorData(false)
        NotificationCenter.default.removeObserver(self)
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    @objc private func receiveHallSensorDatas(_ note: Notification) {
        guard let dictionary = note.userInfo as? [String: Any] else { return }
        let moved = boolValue(dictionary["moved"])
        dataModel.status = moved ? "Absent" : "Present"
        headerView.updateMagnetStatus(dataModel.status)
    }

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.read(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionDatas()
            self.headerView.updateTriggerCount(self.dataModel.count)
            self.headerView.updateMagnetStatus(self.dataModel.status)
            MKBXTCentralManager.shared.notifyHallSensorData(true)
            NotificationCenter.default.addObserver(self,
                                                   selector: #selector(self.receiveHallSensorDatas(_:)),
                                                   name: .mk_bxt_receiveHallSensorStatusChanged,
                                                   object: nil)
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func loadSectionDatas() {
        let cellModel = MKBXTHallSensorStatusCellModel()
        cellModel.isOn = dataModel.isOn
        dataList.append(cellModel)
        tableView.reloadData()
    }

    private func loadSubViews() {
        defaultTitle = "Hall sensor"
        view.backgroundColor = UIColor(red: 242 / 255.0, green: 242 / 255.0, blue: 242 / 255.0, alpha: 1)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.equalTo(5)
            make.right.equalTo(-5)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }

    private func boolValue(_ value: Any?) -> Bool {
        if let value = value as? NSNumber { return value.boolValue }
        if let value = value as? String { return NSString(string: value).boolValue }
        return false
    }
}

extension MKBXTHallSensorController: UITableViewDelegate, UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int {
        1
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        60
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKBXTHallSensorStatusCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        cell.delegate = self
        return cell
    }
}

extension MKBXTHallSensorController: @MainActor MKBXTHallSensorHeaderViewDelegate {
    public func bxt_clearMagneticTriggerCountButtonPressed() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKBXTInterface.bxt_clearHallTriggerCount(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.dataModel.count = "0"
            self.headerView.updateTriggerCount(self.dataModel.count)
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }
}

extension MKBXTHallSensorController: @MainActor MKBXTHallSensorStatusCellDelegate {
    public func bxt_hallSensorStatusChanged(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKBXTInterface.bxt_configPowerOffByHallSensor(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.dataModel.isOn = isOn
            self.dataList[0].isOn = isOn
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self?.tableView.reloadData()
        })
    }
}
