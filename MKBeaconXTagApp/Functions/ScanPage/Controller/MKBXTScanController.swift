import UIKit
@preconcurrency import CoreBluetooth
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI
import MKSwiftBeaconXCustomUI
import MKSwiftBleModule

public final class MKBXTScanController: MKSwiftBaseViewController {
    private let localPasswordKey = "mk_bxt_passwordKey"
    private let searchButtonHeight: CGFloat = 40
    private let headerViewHeight: CGFloat = 90
    private let refreshInterval: TimeInterval = 0.5

    private var dataList: [MKBXTScanInfoCellModel] = []

    private lazy var buttonModel: MKSwiftBXScanSearchButtonModel = {
        let model = MKSwiftBXScanSearchButtonModel()
        model.placeholder = "Edit Filter"
        model.minSearchRssi = -100
        model.searchRssi = -100
        return model
    }()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .white
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private lazy var searchButton: MKSwiftBXScanSearchButton = {
        let button = MKSwiftBXScanSearchButton()
        button.delegate = self
        return button
    }()

    private lazy var refreshIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = bxtImage("bxt_scan_refreshIcon.png")
        return imageView
    }()

    private lazy var refreshButton: UIButton = {
        let button = UIButton(type: .custom)
        button.addTarget(self, action: #selector(refreshButtonPressed), for: .touchUpInside)
        return button
    }()

    private var scanTimer: DispatchSourceTimer?
    nonisolated(unsafe) private var observerRef: CFRunLoopObserver?
    private var isNeedRefresh = false
    private var asciiText = ""

    deinit {
        NSLog("MKBXTScanController销毁")
        NotificationCenter.default.removeObserver(self)
        if let observerRef = observerRef {
            CFRunLoopRemoveObserver(CFRunLoopGetCurrent(), observerRef, .commonModes)
        }
        MKBXTCentralManager.shared.stopScan()
        MKBXTCentralManager.removeFromCentralList()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        startRefresh()
    }

    public override func rightButtonMethod() {
        navigationController?.pushViewController(MKBXTAboutController(), animated: true)
    }

    @objc private func refreshButtonPressed() {
        if MKSwiftBleBaseCentralManager.shared.centralManager.state == .unauthorized {
            showAuthorizationAlert()
            return
        }
        if MKSwiftBleBaseCentralManager.shared.centralManager.state == .poweredOff {
            showBLEDisable()
            return
        }
        refreshButton.isSelected.toggle()
        refreshIcon.layer.removeAnimation(forKey: "mk_refreshAnimationKey")
        if !refreshButton.isSelected {
            MKBXTCentralManager.shared.stopScan()
            return
        }
        dataList.removeAll()
        tableView.reloadData()
        defaultTitle = "DEVICE(\(dataList.count))"
        let animation = CABasicAnimation(keyPath: "transform.rotation.z")
        animation.duration = 2
        animation.fromValue = 0
        animation.toValue = 2 * Double.pi
        animation.autoreverses = false
        animation.repeatCount = .greatestFiniteMagnitude
        animation.isRemovedOnCompletion = false
        refreshIcon.layer.add(animation, forKey: "mk_refreshAnimationKey")
        MKBXTCentralManager.shared.startScan()
    }

    @objc private func startScanDevice() {
        refreshButton.isSelected = false
        refreshButtonPressed()
    }

    private func startRefresh() {
        searchButton.dataModel = buttonModel
        runloopObserver()
        MKBXTCentralManager.shared.delegate = self
        let firstInstall = UserDefaults.standard.object(forKey: "mk_bxt_firstInstall") as? NSNumber
        var afterTime: TimeInterval = 0.5
        if firstInstall == nil {
            UserDefaults.standard.set(false, forKey: "mk_bxt_firstInstall")
            afterTime = 3.5
        }
        perform(#selector(refreshButtonPressed), with: nil, afterDelay: afterTime)
    }

    private func needRefreshList() {
        isNeedRefresh = true
        CFRunLoopWakeUp(CFRunLoopGetMain())
    }

    private func runloopObserver() {
        var timeInterval = Date().timeIntervalSince1970
        observerRef = CFRunLoopObserverCreateWithHandler(
            kCFAllocatorDefault,
            CFRunLoopActivity.allActivities.rawValue,
            true,
            0
        ) { [weak self] _, activity in
            guard let self = self, activity == .beforeWaiting else { return }
            let currentInterval = Date().timeIntervalSince1970
            if currentInterval - timeInterval < self.refreshInterval { return }
            timeInterval = currentInterval
            if self.isNeedRefresh {
                self.tableView.reloadData()
                self.defaultTitle = "DEVICE(\(self.dataList.count))"
                self.isNeedRefresh = false
            }
        }
        if let observerRef = observerRef {
            CFRunLoopAddObserver(CFRunLoopGetCurrent(), observerRef, .commonModes)
        }
    }

    private func updateDataWithBeacon(_ beacon: MKBXTBaseBeacon) {
        guard beacon.frameType != .unknown else { return }
        if !(buttonModel.searchMac ?? "").isEmpty || !(buttonModel.searchName ?? "").isEmpty {
            if beacon.rssi.intValue >= buttonModel.searchRssi {
                filterBeaconWithSearchName(beacon)
            }
            return
        }
        if buttonModel.searchRssi > buttonModel.minSearchRssi {
            if beacon.rssi.intValue >= buttonModel.searchRssi {
                processBeacon(beacon)
            }
            return
        }
        processBeacon(beacon)
    }

    private func filterBeaconWithSearchName(_ beacon: MKBXTBaseBeacon) {
        if beacon.frameType == .tagInfo {
            guard let tempBeacon = beacon as? MKBXTTagInfoBeacon else { return }
            let deviceName = tempBeacon.deviceName ?? ""
            if deviceName.uppercased().contains((buttonModel.searchName ?? "").uppercased()) {
                processBeacon(beacon)
            }
            return
        }
        guard let peripheral = beacon.peripheral else { return }
        let identy = peripheral.identifier.uuidString
        guard let existModel = dataList.first(where: { $0.identifier == identy }) else { return }
        MKBXTScanPageAdopter.updateInfoCellModel(existModel, beaconData: beacon)
        needRefreshList()
    }

    private func processBeacon(_ beacon: MKBXTBaseBeacon) {
        guard let peripheral = beacon.peripheral else { return }
        let identy = peripheral.identifier.uuidString
        if let existModel = dataList.first(where: { $0.identifier == identy }) {
            MKBXTScanPageAdopter.updateInfoCellModel(existModel, beaconData: beacon)
            needRefreshList()
            return
        }
        let deviceModel = MKBXTScanPageAdopter.parseBaseBeaconToInfoModel(beacon)
        dataList.append(deviceModel)
        needRefreshList()
    }

    private func connectPeripheral(_ peripheral: CBPeripheral) {
        refreshIcon.layer.removeAnimation(forKey: "mk_refreshAnimationKey")
        MKBXTCentralManager.shared.stopScan()
        scanTimer?.cancel()
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        MKBXTCentralManager.shared.readNeedPassword(peripheral: peripheral, sucBlock: { [weak self] result in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            if (result["state"] as? String) == "00" {
                self.connectDeviceWithoutPassword(peripheral)
                return
            }
            self.connectDeviceWithPassword(peripheral)
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self?.connectFailed()
        })
    }

    private func connectDeviceWithPassword(_ peripheral: CBPeripheral) {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: { [weak self] in
            guard let self = self else { return }
            self.refreshButton.isSelected = false
            self.refreshButtonPressed()
        })
        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            self?.startConnectPeripheral(peripheral, needPassword: true)
        })
        let localPassword = UserDefaults.standard.string(forKey: localPasswordKey) ?? ""
        asciiText = localPassword
        let textField = MKSwiftAlertViewTextField(
            textValue: localPassword,
            placeholder: "No more than 16 characters.",
            textFieldType: .normal,
            maxLength: 16,
            handler: { [weak self] text in
                self?.asciiText = text
            }
        )
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.addTextField(textField)
        alertView.showAlert(title: "Enter password",
                            message: "Please enter connection password.",
                            notificationName: "mk_bxt_needDismissAlert")
    }

    private func connectDeviceWithoutPassword(_ peripheral: CBPeripheral) {
        startConnectPeripheral(peripheral, needPassword: false)
    }

    private func startConnectPeripheral(_ peripheral: CBPeripheral, needPassword: Bool) {
        if needPassword {
            if asciiText.isEmpty {
                view.showCentralToast("Password cannot be empty.")
                return
            }
            if asciiText.count > 16 {
                view.showCentralToast("No more than 16 characters.")
                return
            }
        }
        MKSwiftHudManager.shared.showHUD(with: "Connecting...", in: view, isPenetration: false)
        MKBXTConnectManager.shared.connectDevice(
            peripheral: peripheral,
            password: needPassword ? asciiText : "",
            sucBlock: { [weak self] in
                guard let self = self else { return }
                if !self.asciiText.isEmpty && self.asciiText.count <= 16 {
                    UserDefaults.standard.set(self.asciiText, forKey: self.localPasswordKey)
                }
                MKSwiftHudManager.shared.hide()
                self.perform(#selector(self.pushTabBarPage), with: nil, afterDelay: 0.6)
            },
            failedBlock: { [weak self] error in
                MKSwiftHudManager.shared.hide()
                self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
                self?.connectFailed()
            }
        )
    }

    @objc private func pushTabBarPage() {
        let controller = MKBXTTabBarController()
        controller.modalPresentationStyle = .fullScreen
        present(controller, animated: true) { [weak self] in
            controller.bxtDelegate = self
        }
    }

    private func connectFailed() {
        refreshButton.isSelected = false
        refreshButtonPressed()
    }

    private func showAuthorizationAlert() {
        let alertController = UIAlertController(
            title: "",
            message: "This function requires Bluetooth authorization, please enable MK Tag permission in Settings-Privacy-Bluetooth.",
            preferredStyle: .alert
        )
        alertController.addAction(UIAlertAction(title: "OK", style: .default))
        present(alertController, animated: true)
    }

    private func showBLEDisable() {
        let alertController = UIAlertController(
            title: "",
            message: "The current system of bluetooth is not available!",
            preferredStyle: .alert
        )
        alertController.addAction(UIAlertAction(title: "OK", style: .default))
        present(alertController, animated: true)
    }

    private func loadSubViews() {
        view.backgroundColor = MKColor.rgb(237, 243, 250)
        leftButton.isHidden = true
        rightButton.setImage(bxtImage("bxt_scanRightAboutIcon.png"), for: .normal)
        defaultTitle = "DEVICE(0)"

        let topView = UIView()
        topView.backgroundColor = MKColor.rgb(237, 243, 250)
        view.addSubview(topView)
        topView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.height.equalTo(searchButtonHeight + 2 * 15)
        }

        refreshButton.addSubview(refreshIcon)
        topView.addSubview(refreshButton)
        refreshIcon.snp.makeConstraints { make in
            make.centerX.equalTo(refreshButton)
            make.centerY.equalTo(refreshButton)
            make.width.height.equalTo(22)
        }
        refreshButton.snp.makeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(40)
            make.top.equalTo(15)
            make.height.equalTo(40)
        }
        topView.addSubview(searchButton)
        searchButton.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(refreshButton.snp.left).offset(-10)
            make.top.equalTo(15)
            make.height.equalTo(searchButtonHeight)
        }

        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.equalTo(10)
            make.right.equalTo(-10)
            make.top.equalTo(topView.snp.bottom)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 5))
        }
    }
}

extension MKBXTScanController: UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList[section].advertiseList.count + 1
    }

    public func tableView(_ tableView: UITableView,
                          cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row == 0 {
            let cell = MKBXTScanDeviceInfoCell.initCellWithTableView(tableView)
            cell.dataModel = dataList[indexPath.section]
            cell.delegate = self
            return cell
        }
        let model = dataList[indexPath.section]
        return MKBXTScanPageAdopter.loadCellWithTableView(
            tableView,
            dataModel: model.advertiseList[indexPath.row - 1]
        )
    }
}

extension MKBXTScanController: UITableViewDelegate {
    public func tableView(_ tableView: UITableView,
                          heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.row == 0 { return headerViewHeight }
        let model = dataList[indexPath.section]
        return MKBXTScanPageAdopter.loadCellHeightWithDataModel(
            model.advertiseList[indexPath.row - 1]
        )
    }

    public func tableView(_ tableView: UITableView,
                          heightForHeaderInSection section: Int) -> CGFloat {
        section == 0 ? 0 : 5
    }

    public func tableView(_ tableView: UITableView,
                          viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        let sectionData = MKSwiftTableSectionLineHeaderModel()
        sectionData.contentColor = MKColor.rgb(237, 243, 250)
        headerView.headerModel = sectionData
        return headerView
    }
}

extension MKBXTScanController: @MainActor MKSwiftBXScanSearchButtonDelegate {
    public func mk_bx_scanSearchButtonMethod() {
        MKBXTScanFilterView.showSearchName(
            buttonModel.searchName,
            rssi: buttonModel.searchRssi,
            searchBlock: { [weak self] searchName, searchRssi in
                guard let self = self else { return }
                self.buttonModel.searchRssi = searchRssi
                self.buttonModel.searchName = searchName
                self.searchButton.dataModel = self.buttonModel
                self.refreshButton.isSelected = false
                self.refreshButtonPressed()
            }
        )
    }

    public func mk_bx_scanSearchButtonClearMethod() {
        buttonModel.searchRssi = -100
        buttonModel.searchMac = ""
        buttonModel.searchName = ""
        refreshButton.isSelected = false
        refreshButtonPressed()
    }
}

extension MKBXTScanController: @MainActor MKBXTCentralManagerScanDelegate {
    public func mk_bxt_receiveBeacon(_ beaconList: [MKBXTBaseBeacon]) {
        for beacon in beaconList {
            updateDataWithBeacon(beacon)
        }
    }

    public func mk_bxt_stopScan() {
        if refreshButton.isSelected {
            refreshIcon.layer.removeAnimation(forKey: "mk_refreshAnimationKey")
            refreshButton.isSelected = false
        }
    }
}

extension MKBXTScanController: @MainActor MKBXTScanDeviceInfoCellDelegate {
    public func mk_bxt_connectPeripheral(_ peripheral: CBPeripheral) {
        connectPeripheral(peripheral)
    }
}

extension MKBXTScanController: @MainActor MKBXTTabBarControllerDelegate {
    public func mk_bxt_needResetScanDelegate(_ need: Bool) {
        if need {
            MKBXTCentralManager.shared.delegate = self
        }
        perform(#selector(startScanDevice), with: nil, afterDelay: need ? 1 : 0.1)
    }
}
