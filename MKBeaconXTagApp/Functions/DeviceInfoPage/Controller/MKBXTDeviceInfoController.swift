import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTDeviceInfoController: MKSwiftBaseViewController {
    private lazy var tableView: MKSwiftBaseTableView = {
        let view = MKSwiftBaseTableView(frame: .zero, style: .plain)
        view.delegate = self
        view.dataSource = self
        return view
    }()

    private var dataList: [MKSwiftNormalTextCellModel] = []
    private let dataModel = MKBXTDeviceInfoModel()

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        readDatasFromDevice()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
    }

    public override func leftButtonMethod() {
        NotificationCenter.default.post(
            name: Notification.Name("mk_bxt_popToRootViewControllerNotification"),
            object: nil
        )
    }

    private func readDatasFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellModels()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func updateCellModels() {
        guard dataList.count == 8 else { return }
        dataList[0].rightMsg = dataModel.voltage + "mV"
        dataList[1].rightMsg = dataModel.macAddress
        dataList[2].rightMsg = dataModel.productMode
        dataList[3].rightMsg = dataModel.software
        dataList[4].rightMsg = dataModel.firmware
        dataList[5].rightMsg = dataModel.hardware
        dataList[6].rightMsg = dataModel.manuDate
        dataList[7].rightMsg = dataModel.manu
        tableView.reloadData()
    }

    private func loadSectionDatas() {
        let leftMessages = [
            "Battery voltage", "MAC address", "Product model", "Software version",
            "Firmware version", "Hardware version", "Manufacture date", "Manufacturer"
        ]
        for message in leftMessages {
            let model = MKSwiftNormalTextCellModel()
            model.leftMsg = message
            dataList.append(model)
        }
        tableView.reloadData()
    }

    private func loadSubViews() {
        defaultTitle = "DEVICE"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

extension MKBXTDeviceInfoController: UITableViewDelegate, UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int { 1 }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView,
                          cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        return cell
    }
}
