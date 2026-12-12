import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTSensorConfigController: MKSwiftBaseViewController {
    /// 霍尔开关机状态
    public var hallStatus: Bool = false
    /// 是否支持三轴
    public var supportThreeAcc: Bool = false

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .white
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftNormalTextCellModel] = []
    private var section1List: [MKSwiftNormalTextCellModel] = []

    deinit {
        NSLog("MKBXTSensorConfigController销毁")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
    }

    private func loadSectionDatas() {
        let cellModel1 = MKSwiftNormalTextCellModel()
        cellModel1.leftMsg = "3-axis accelerometer"
        cellModel1.showRightIcon = true
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftNormalTextCellModel()
        cellModel2.leftMsg = "Hall sensor"
        cellModel2.showRightIcon = true
        section1List.append(cellModel2)

        tableView.reloadData()
    }

    private func loadSubViews() {
        defaultTitle = "Sensor configurations"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

extension MKBXTSensorConfigController: UITableViewDelegate, UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int {
        2
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return supportThreeAcc ? section0List.count : 0 }
        if section == 1 { return hallStatus ? 0 : section1List.count }
        return 0
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        if indexPath.section == 0 {
            cell.dataModel = section0List[indexPath.row]
        } else {
            cell.dataModel = section1List[indexPath.row]
        }
        return cell
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 && indexPath.row == 0 {
            let controller = MKBXTAccelerationController()
            navigationController?.pushViewController(controller, animated: true)
            return
        }
        if indexPath.section == 1 && indexPath.row == 0 {
            let controller = MKBXTHallSensorController()
            navigationController?.pushViewController(controller, animated: true)
        }
    }
}
