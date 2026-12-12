import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTSlotController: MKSwiftBaseViewController {
    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var dataList: [MKSwiftNormalTextCellModel] = []
    private let dataModel = MKBXTSlotModel()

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
        NotificationCenter.default.post(name: Notification.Name("mk_bxt_popToRootViewControllerNotification"), object: nil)
    }

    private func readDatasFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            MKSwiftHudManager.shared.hide()
            self?.updateCellModels()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func updateCellModels() {
        dataList[0].rightMsg = dataModel.slot1
        dataList[1].rightMsg = dataModel.slot2
        dataList[2].rightMsg = dataModel.slot3
        dataList[3].rightMsg = dataModel.slot4
        dataList[4].rightMsg = dataModel.slot5
        dataList[5].rightMsg = dataModel.slot6
        tableView.reloadData()
    }

    private func loadSectionDatas() {
        for index in 1...6 {
            let model = MKSwiftNormalTextCellModel()
            model.leftMsg = "SLOT\(index)"
            dataList.append(model)
        }
        tableView.reloadData()
    }

    private func loadSubViews() {
        defaultTitle = "SLOT"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

extension MKBXTSlotController: UITableViewDelegate, UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int { 1 }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 44 }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        return cell
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let controller = MKBXTSlotConfigController()
        controller.slotIndex = indexPath.row
        navigationController?.pushViewController(controller, animated: true)
    }
}
