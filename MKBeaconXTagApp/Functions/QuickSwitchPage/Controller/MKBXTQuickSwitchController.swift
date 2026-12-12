import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI
import MKSwiftBeaconXCustomUI

public final class MKBXTQuickSwitchController: MKSwiftBaseViewController {
    private lazy var collectionView: UICollectionView = {
        let layout = MKBXQuickSwitchCellLayout()
        layout.sectionInset = UIEdgeInsets(top: 11, left: 11, bottom: 0, right: 11)
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = MKColor.rgb(246, 247, 251)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.alwaysBounceVertical = true
        collectionView.register(MKBXQuickSwitchCell.self,
                                forCellWithReuseIdentifier: "MKBXQuickSwitchCellIdenty")
        return collectionView
    }()

    private var dataList: [MKBXQuickSwitchCellModel] = []
    private let dataModel = MKBXTQuickSwitchModel()

    deinit {
        NSLog("MKBXTQuickSwitchController销毁")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    private func quickSwitchStatusChanged(_ isOn: Bool, index: Int) {
        switch index {
        case 0:
            configConnectEnable(isOn)
        case 1:
            configTriggerLEDIndicator(isOn)
        case 2:
            configPasswordVerification(isOn)
        case 3:
            configScanResponsePacket(isOn)
        default:
            break
        }
    }

    private func configConnectEnable(_ connect: Bool) {
        if connect {
            setConnectStatusToDevice(connect)
            return
        }
        let alertView = MKSwiftAlertView()
        alertView.addAction(MKSwiftAlertViewAction(title: "Cancel", handler: { [weak self] in
            self?.collectionView.reloadData()
        }))
        alertView.addAction(MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            self?.setConnectStatusToDevice(connect)
        }))
        alertView.showAlert(title: "Warning!",
                            message: "Are you sure to set the Beacon non-connectable？",
                            notificationName: "mk_bxt_needDismissAlert")
    }

    private func setConnectStatusToDevice(_ connect: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBXTInterface.bxt_configConnectable(connect, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.dataModel.connectable = connect
            self.dataList[0].isOn = connect
            self.view.showCentralToast("Success!")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.collectionView.reloadData()
        })
    }

    private func configTriggerLEDIndicator(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBXTInterface.bxt_configTriggerLEDIndicatorStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.dataModel.trigger = isOn
            self.dataList[1].isOn = isOn
            self.view.showCentralToast("Success!")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.collectionView.reloadData()
        })
    }

    private func configPasswordVerification(_ isOn: Bool) {
        if isOn {
            commandForPasswordVerification(isOn)
            return
        }
        let alertView = MKSwiftAlertView()
        alertView.addAction(MKSwiftAlertViewAction(title: "Cancel", handler: { [weak self] in
            self?.collectionView.reloadData()
        }))
        alertView.addAction(MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            self?.commandForPasswordVerification(isOn)
        }))
        alertView.showAlert(title: "Warning!",
                            message: "If Password verification is disabled, it will not need password to connect the Beacon.",
                            notificationName: "mk_bxt_needDismissAlert")
    }

    private func commandForPasswordVerification(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBXTInterface.bxt_configPasswordVerification(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.dataList[2].isOn = isOn
            MKBXTConnectManager.shared.needPassword = isOn
            self.view.showCentralToast("Success!")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.collectionView.reloadData()
        })
    }

    private func configScanResponsePacket(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBXTInterface.bxt_configScanResponsePacket(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.dataModel.scanResponse = isOn
            self.dataList[3].isOn = isOn
            self.view.showCentralToast("Success!")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.collectionView.reloadData()
        })
    }

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.read(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionData()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func loadSectionData() {
        let cellModel1 = MKBXQuickSwitchCellModel()
        cellModel1.index = 0
        cellModel1.titleMsg = "Connectable status"
        cellModel1.isOn = dataModel.connectable
        dataList.append(cellModel1)

        let cellModel2 = MKBXQuickSwitchCellModel()
        cellModel2.index = 1
        cellModel2.titleMsg = "Trigger LED indicator"
        cellModel2.isOn = dataModel.trigger
        dataList.append(cellModel2)

        let cellModel3 = MKBXQuickSwitchCellModel()
        cellModel3.index = 2
        cellModel3.titleMsg = "Password verification"
        cellModel3.isOn = dataModel.passwordVerification
        dataList.append(cellModel3)

        collectionView.reloadData()
    }

    private func loadSubViews() {
        defaultTitle = "Quick switch"
        view.backgroundColor = MKColor.rgb(242, 242, 242)
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

extension MKBXTQuickSwitchController: UICollectionViewDataSource {
    public func numberOfSections(in collectionView: UICollectionView) -> Int {
        1
    }

    public func collectionView(_ collectionView: UICollectionView,
                               numberOfItemsInSection section: Int) -> Int {
        dataList.count
    }

    public func collectionView(_ collectionView: UICollectionView,
                               cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "MKBXQuickSwitchCellIdenty",
            for: indexPath
        ) as! MKBXQuickSwitchCell
        cell.dataModel = dataList[indexPath.row]
        cell.delegate = self
        return cell
    }
}

extension MKBXTQuickSwitchController: UICollectionViewDelegateFlowLayout {
    public func collectionView(_ collectionView: UICollectionView,
                               layout collectionViewLayout: UICollectionViewLayout,
                               sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: (MKScreen.width - 3 * 11) / 2, height: 85)
    }
}

extension MKBXTQuickSwitchController: @MainActor MKBXQuickSwitchCellDelegate {
    public func mk_swift_bx_quickSwitchStatusChanged(_ isOn: Bool, index: Int) {
        quickSwitchStatusChanged(isOn, index: index)
    }
}
