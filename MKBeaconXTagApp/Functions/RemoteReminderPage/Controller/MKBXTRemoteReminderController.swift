import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTRemoteReminderController: MKSwiftBaseViewController {
    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = UIColor(red: 242 / 255.0, green: 242 / 255.0, blue: 242 / 255.0, alpha: 1)
        tableView.separatorStyle = .none
        return tableView
    }()

    private var section0List: [MKBXTRemoteReminderCellModel] = []
    private var section1List: [MKSwiftTextFieldCellModel] = []
    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []
    private let dataModel = MKBXTRemoteReminderModel()

    deinit {
        NSLog("MKBXTRemoteReminderController销毁")
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        view.bxt_registerInputDodger(originalY: view.frame.origin.y, shiftHeight: 50)
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
    }

    private func reminderLED() {
        guard !dataModel.blinkingTime.isEmpty,
              let blinkingTime = Int(dataModel.blinkingTime),
              blinkingTime >= 1,
              blinkingTime <= 600 else {
            view.showCentralToast("Blink Time Error")
            return
        }
        guard !dataModel.blinkingInterval.isEmpty,
              let blinkingInterval = Int(dataModel.blinkingInterval),
              blinkingInterval >= 1,
              blinkingInterval <= 100 else {
            view.showCentralToast("Blink Interval Error")
            return
        }
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKBXTInterface.bxt_configRemoteReminderLEDNotiParams(blinkingTime: blinkingTime,
                                                              blinkingInterval: blinkingInterval,
                                                              sucBlock: { [weak self] in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast("Success")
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
        let cellModel = MKBXTRemoteReminderCellModel()
        cellModel.msg = "LED notification"
        cellModel.index = 0
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Blinking time"
        cellModel1.textPlaceholder = "1~600"
        cellModel1.textFieldValue = dataModel.blinkingTime
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.unit = "x 1s"
        cellModel1.maxLength = 3
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Blinking interval"
        cellModel2.textPlaceholder = "1~100"
        cellModel2.textFieldValue = dataModel.blinkingInterval
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.unit = "x 100ms"
        cellModel2.maxLength = 3
        section1List.append(cellModel2)
    }

    private func loadSubViews() {
        defaultTitle = "Remote reminder"
        view.backgroundColor = UIColor(red: 242 / 255.0, green: 242 / 255.0, blue: 242 / 255.0, alpha: 1)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

extension MKBXTRemoteReminderController: UITableViewDelegate, UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return section0List.count }
        if section == 1 { return section1List.count }
        return 0
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        section == 0 ? 10 : 0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKBXTRemoteReminderCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
        cell.dataModel = section1List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

extension MKBXTRemoteReminderController: @MainActor MKSwiftTextFieldCellDelegate {
    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            dataModel.blinkingTime = textValue
            section1List[0].textFieldValue = textValue
            return
        }
        if index == 1 {
            dataModel.blinkingInterval = textValue
            section1List[1].textFieldValue = textValue
        }
    }
}

extension MKBXTRemoteReminderController: @MainActor MKBXTRemoteReminderCellDelegate {
    public func bxt_remindButtonPressed(_ index: Int) {
        if index == 0 {
            reminderLED()
        }
    }
}
