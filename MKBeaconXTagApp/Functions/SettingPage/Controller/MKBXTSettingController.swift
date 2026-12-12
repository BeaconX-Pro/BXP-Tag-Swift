import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTSettingController: MKSwiftBaseViewController {
    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftNormalTextCellModel] = []
    private var section1List: [MKSwiftNormalTextCellModel] = []
    private var section2List: [MKSwiftNormalTextCellModel] = []
    private var section3List: [MKSwiftNormalTextCellModel] = []
    private var section4List: [MKSwiftNormalTextCellModel] = []

    private var dfuModule = false
    private var passwordAsciiStr = ""
    private var confirmAsciiStr = ""
    private let dataModel = MKBXTSettingModel()

    deinit {
        NSLog("MKBXTSettingController销毁")
        NotificationCenter.default.removeObserver(self)
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if dfuModule { return }
        readDatas()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(deviceStartDFUProcess),
            name: Notification.Name("mk_bxt_startDfuProcessNotification"),
            object: nil
        )
    }

    public override func leftButtonMethod() {
        NotificationCenter.default.post(
            name: Notification.Name("mk_bxt_popToRootViewControllerNotification"),
            object: nil
        )
    }

    @objc private func deviceStartDFUProcess() {
        dfuModule = true
    }

    private func readDatas() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSection0Datas()
            self.loadSection1Datas()
            self.loadSection2Datas()
            self.loadSection3Datas()
            self.loadSection4Datas()
            self.tableView.reloadData()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func loadSection0Datas() {
        section0List.removeAll()
        if dataModel.supportThreeAcc || !dataModel.hallStatus {
            let model = MKSwiftNormalTextCellModel()
            model.showRightIcon = true
            model.leftMsg = "Sensor configurations"
            model.methodName = "pushSensorConfigPage"
            section0List.append(model)
        }

        let quickSwitchModel = MKSwiftNormalTextCellModel()
        quickSwitchModel.showRightIcon = true
        quickSwitchModel.leftMsg = "Quick switch"
        quickSwitchModel.methodName = "pushQuickSwitchPage"
        section0List.append(quickSwitchModel)
    }

    @objc private func pushSensorConfigPage() {
        let controller = MKBXTSensorConfigController()
        controller.hallStatus = dataModel.hallStatus
        controller.supportThreeAcc = dataModel.supportThreeAcc
        navigationController?.pushViewController(controller, animated: true)
    }

    @objc private func pushQuickSwitchPage() {
        navigationController?.pushViewController(MKBXTQuickSwitchController(), animated: true)
    }

    @objc private func powerOff() {
        let alertView = MKSwiftAlertView()
        alertView.addAction(MKSwiftAlertViewAction(title: "Cancel", handler: {}))
        alertView.addAction(MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            self?.commandPowerOff()
        }))
        alertView.showAlert(
            title: "Warning!",
            message: "Are you sure to turn off the Beacon?Please make sure the Beacon has a button to turn on!",
            notificationName: "mk_bxt_needDismissAlert"
        )
    }

    private func commandPowerOff() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBXTInterface.bxt_configPowerOff(sucBlock: {
            MKSwiftHudManager.shared.hide()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func loadSection1Datas() {
        section1List.removeAll()
        if MKBXTConnectManager.shared.needPassword {
            let resetModel = MKSwiftNormalTextCellModel()
            resetModel.leftMsg = "Reset Beacon"
            resetModel.showRightIcon = true
            resetModel.methodName = "factoryReset"
            section1List.append(resetModel)
        }
        if !MKBXTConnectManager.shared.password.isEmpty && MKBXTConnectManager.shared.needPassword {
            let passwordModel = MKSwiftNormalTextCellModel()
            passwordModel.leftMsg = "Modify password"
            passwordModel.showRightIcon = true
            passwordModel.methodName = "configPassword"
            section1List.append(passwordModel)
        }
    }

    @objc private func configPassword() {
        let passwordField = MKSwiftAlertViewTextField(
            textValue: "",
            placeholder: "Enter new password",
            textFieldType: .normal,
            maxLength: 16,
            handler: { [weak self] text in
                self?.passwordAsciiStr = text
            }
        )
        let confirmField = MKSwiftAlertViewTextField(
            textValue: "",
            placeholder: "Enter new password again",
            textFieldType: .normal,
            maxLength: 16,
            handler: { [weak self] text in
                self?.confirmAsciiStr = text
            }
        )

        let alertView = MKSwiftAlertView()
        alertView.addAction(MKSwiftAlertViewAction(title: "Cancel", handler: {}))
        alertView.addAction(MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            self?.setPasswordToDevice()
        }))
        alertView.addTextField(passwordField)
        alertView.addTextField(confirmField)
        alertView.showAlert(
            title: "Modify password",
            message: "Note:The password should not be exceed 16 characters in length.",
            notificationName: "mk_bxb_needDismissAlert"
        )
    }

    private func setPasswordToDevice() {
        let password = passwordAsciiStr
        let confirmPassword = confirmAsciiStr
        guard !password.isEmpty,
              !confirmPassword.isEmpty,
              password.utf16.count <= 16,
              confirmPassword.utf16.count <= 16 else {
            view.showCentralToast("Length error.")
            return
        }
        guard password == confirmPassword else {
            view.showCentralToast("Password not match! Please try again.")
            return
        }
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBXTInterface.bxt_configConnectPassword(password, sucBlock: {
            MKSwiftHudManager.shared.hide()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    @objc private func factoryReset() {
        let alertView = MKSwiftAlertView()
        alertView.addAction(MKSwiftAlertViewAction(title: "Cancel", handler: {}))
        alertView.addAction(MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            self?.sendResetCommandToDevice()
        }))
        alertView.showAlert(
            title: "Warning!",
            message: "Are you sure to reset the Beacon?",
            notificationName: "mk_bxt_needDismissAlert"
        )
    }

    private func sendResetCommandToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBXTInterface.bxt_factoryReset(sucBlock: {
            MKSwiftHudManager.shared.hide()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func loadSection2Datas() {
        section2List.removeAll()
        let model = MKSwiftNormalTextCellModel()
        model.leftMsg = "DFU"
        model.showRightIcon = true
        model.methodName = "pushDFUPage"
        section2List.append(model)
    }

    @objc private func pushDFUPage() {
        navigationController?.pushViewController(MKBXTUpdateController(), animated: true)
    }

    private func loadSection3Datas() {
        section3List.removeAll()
        let model = MKSwiftNormalTextCellModel()
        model.leftMsg = "Remote reminder"
        model.showRightIcon = true
        model.methodName = "pushRemoteReminder"
        section3List.append(model)
    }

    @objc private func pushRemoteReminder() {
        navigationController?.pushViewController(MKBXTRemoteReminderController(), animated: true)
    }

    private func loadSection4Datas() {
        section4List.removeAll()
        if dataModel.supportBatteryReset {
            let model = MKSwiftNormalTextCellModel()
            model.leftMsg = "Reset Battery"
            model.showRightIcon = true
            model.methodName = "resetBattery"
            section4List.append(model)
        }
    }

    @objc private func resetBattery() {
        let alertView = MKSwiftAlertView()
        alertView.addAction(MKSwiftAlertViewAction(title: "Cancel", handler: {}))
        alertView.addAction(MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            self?.sendBatteryResetToDevice()
        }))
        alertView.showAlert(
            title: "Warning!",
            message: "*Please ensure you have replaced the new battery for this beacon before reset the Battery",
            notificationName: "mk_bxt_needDismissAlert"
        )
    }

    private func sendBatteryResetToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBXTInterface.bxt_resetBattery(sucBlock: { [weak self] in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast("Reset battery success!")
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func loadSubViews() {
        defaultTitle = "SETTING"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }

    private func performMethod(named methodName: String) {
        guard !methodName.isEmpty else { return }
        let selector = NSSelectorFromString(methodName)
        guard responds(to: selector) else { return }
        perform(selector, with: nil)
    }

    private func model(at indexPath: IndexPath) -> MKSwiftNormalTextCellModel? {
        switch indexPath.section {
        case 0: return section0List[indexPath.row]
        case 1: return section1List[indexPath.row]
        case 2: return section2List[indexPath.row]
        case 3: return section3List[indexPath.row]
        case 4: return section4List[indexPath.row]
        default: return nil
        }
    }
}

extension MKBXTSettingController: UITableViewDelegate, UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int {
        5
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return section0List.count
        case 1: return section1List.count
        case 2: return section2List.count
        case 3: return section3List.count
        case 4: return section4List.count
        default: return 0
        }
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView,
                          cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = model(at: indexPath)
        return cell
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let cellModel = model(at: indexPath) else { return }
        performMethod(named: cellModel.methodName)
    }
}
