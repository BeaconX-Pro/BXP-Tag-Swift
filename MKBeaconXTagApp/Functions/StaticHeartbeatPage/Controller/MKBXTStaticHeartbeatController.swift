import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

private let noteMsg1 = "*Before enabling the static heartbeat function, please ensure that all active SLOTs have enabled the Motion detection trigger function."
private let noteMsg2 = "*Please ensure that all active SLOTs have enabled the Motion detection trigger function."
private let noteMsg3 = "*Please ensure that the configured static cycle time value is greater than the maximum keep static time value parameter configured for all enabled SLOTs' Motion detection trigger function parameters."

public final class MKBXTStaticHeartbeatController: MKSwiftBaseViewController {
    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = UIColor(red: 242 / 255.0, green: 242 / 255.0, blue: 242 / 255.0, alpha: 1)
        tableView.tableFooterView = makeFootView()
        return tableView
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []
    private var section1List: [MKSwiftTextFieldCellModel] = []
    private let dataModel = MKBXTStaticHeartbeatModel()

    private lazy var noteLabel1 = makeNoteLabel(noteMsg1)
    private lazy var noteLabel2 = makeNoteLabel(noteMsg2)
    private lazy var noteLabel3 = makeNoteLabel(noteMsg3)

    deinit {
        NSLog("MKBXTStaticHeartbeatController销毁")
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        view.bxt_registerInputDodger(originalY: view.frame.origin.y, shiftHeight: 50)
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    private func saveDataToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.configData(sucBlock: { [weak self] in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            MKSwiftHudManager.shared.hide()
            self?.loadSectionDatas()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func updateNoteMsg() {
        noteLabel1.isHidden = dataModel.isOn
        noteLabel2.isHidden = !dataModel.isOn
        noteLabel3.isHidden = !dataModel.isOn
    }

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        updateNoteMsg()
        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Static heartbeat"
        cellModel.isOn = dataModel.isOn
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Static cycle time"
        cellModel1.textPlaceholder = "1~65535"
        cellModel1.textFieldValue = dataModel.cycleTime
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.unit = "x 60s"
        cellModel1.maxLength = 5
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Adv duration"
        cellModel2.textPlaceholder = "1~65535"
        cellModel2.textFieldValue = dataModel.advDuration
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.unit = "x 1s"
        cellModel2.maxLength = 5
        section1List.append(cellModel2)
    }

    private func loadSubViews() {
        defaultTitle = "Static heartbeat"
        view.backgroundColor = UIColor(red: 242 / 255.0, green: 242 / 255.0, blue: 242 / 255.0, alpha: 1)
        rightButton.setImage(bxtImage("bxt_slotSaveIcon.png"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }

    private func makeFootView() -> UIView {
        let footView = UIView(frame: CGRect(x: 0, y: 0, width: MKScreen.width, height: 150))
        footView.backgroundColor = UIColor(red: 242 / 255.0, green: 242 / 255.0, blue: 242 / 255.0, alpha: 1)
        let maxSize = CGSize(width: MKScreen.width - 2 * 15, height: .greatestFiniteMagnitude)
        let noteSize1 = noteMsg1.size(withFont: noteLabel1.font, maxSize: maxSize)
        let noteSize2 = noteMsg2.size(withFont: noteLabel2.font, maxSize: maxSize)
        let noteSize3 = noteMsg3.size(withFont: noteLabel3.font, maxSize: maxSize)
        let noteHeight1 = max(noteSize1.height, noteSize2.height)
        let noteRect1 = CGRect(x: 15, y: 20, width: MKScreen.width - 2 * 15, height: noteHeight1)
        footView.addSubview(noteLabel1)
        noteLabel1.frame = noteRect1
        footView.addSubview(noteLabel2)
        noteLabel2.frame = noteRect1
        let noteRect3 = CGRect(x: 15,
                               y: 20 + noteHeight1 + 15,
                               width: MKScreen.width - 2 * 15,
                               height: noteSize3.height)
        footView.addSubview(noteLabel3)
        noteLabel3.frame = noteRect3
        return footView
    }

    private func makeNoteLabel(_ message: String) -> UILabel {
        let label = UILabel()
        label.textColor = UIColor(red: 229 / 255.0, green: 173 / 255.0, blue: 140 / 255.0, alpha: 1)
        label.textAlignment = .left
        label.numberOfLines = 0
        label.font = MKFont.font(11)
        label.text = message
        return label
    }
}

extension MKBXTStaticHeartbeatController: UITableViewDelegate, UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int {
        2
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return section0List.count }
        if section == 1 { return dataModel.isOn ? section1List.count : 0 }
        return 0
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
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

extension MKBXTStaticHeartbeatController: @MainActor MKSwiftTextSwitchCellDelegate {
    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        guard index == 0 else { return }
        dataModel.isOn = isOn
        section0List[0].isOn = isOn
        updateNoteMsg()
        tableView.reloadData()
    }
}

extension MKBXTStaticHeartbeatController: @MainActor MKSwiftTextFieldCellDelegate {
    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            dataModel.cycleTime = textValue
            section1List[0].textFieldValue = textValue
            return
        }
        if index == 1 {
            dataModel.advDuration = textValue
            section1List[1].textFieldValue = textValue
        }
    }
}
