import UIKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public protocol MKBXTTabBarControllerDelegate: AnyObject {
    func mk_bxt_needResetScanDelegate(_ need: Bool)
}

public final class MKBXTTabBarController: UITabBarController {
    public weak var bxtDelegate: MKBXTTabBarControllerDelegate?

    private var disconnectType = false
    private var dfu = false

    deinit {
        NSLog("MKBXTTabBarController销毁")
        NotificationCenter.default.removeObserver(self)
    }

    public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if !(navigationController?.viewControllers.contains(self) ?? false) {
            MKBXTCentralManager.shared.disconnect()
        }
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubPages()
        addNotifications()
    }

    private func addNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(gotoScanPage),
            name: Notification.Name("mk_bxt_popToRootViewControllerNotification"),
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(dfuUpdateComplete),
            name: Notification.Name("mk_bxt_centralDeallocNotification"),
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(centralManagerStateChanged),
            name: .mk_bxt_centralManagerStateChanged,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(disconnectTypeNotification(_:)),
            name: .mk_bxt_deviceDisconnectType,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(deviceConnectStateChanged),
            name: .mk_bxt_peripheralConnectStateChanged,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(deviceStartDFUProcess),
            name: Notification.Name("mk_bxt_startDfuProcessNotification"),
            object: nil
        )
    }

    @objc private func gotoScanPage() {
        dismiss(animated: true) { [weak self] in
            self?.bxtDelegate?.mk_bxt_needResetScanDelegate(false)
        }
    }

    @objc private func dfuUpdateComplete() {
        dismiss(animated: true) { [weak self] in
            self?.bxtDelegate?.mk_bxt_needResetScanDelegate(true)
        }
    }

    @objc private func disconnectTypeNotification(_ note: Notification) {
        let type = note.userInfo?["type"] as? String ?? ""
        disconnectType = true
        if type == "02" {
            showAlertWithMsg("Modify password success! Please reconnect the Device.", title: "")
            return
        }
        if type == "03" {
            showAlertWithMsg("Factory reset successfully!Please reconnect the device.", title: "Factory Reset")
            return
        }
        if type == "04" {
            gotoScanPage()
        }
    }

    @objc private func centralManagerStateChanged() {
        if disconnectType || dfu { return }
        if MKBXTCentralManager.shared.centralStatus() != .enable {
            showAlertWithMsg("The current system of bluetooth is not available!", title: "Dismiss")
        }
    }

    @objc private func deviceConnectStateChanged() {
        if disconnectType || dfu { return }
        showAlertWithMsg("The device is disconnected.", title: "Dismiss")
    }

    @objc private func deviceStartDFUProcess() {
        dfu = true
    }

    private func showAlertWithMsg(_ msg: String, title: String) {
        NotificationCenter.default.post(name: Notification.Name("mk_bxt_needDismissAlert"), object: nil)
        NotificationCenter.default.post(
            name: Notification.Name("mk_customUIModule_dismissPickView"),
            object: nil
        )

        let alertView = MKSwiftAlertView()
        alertView.addAction(MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            self?.gotoScanPage()
        }))
        alertView.showAlert(
            title: title,
            message: msg,
            notificationName: "mk_bxt_needDismissAlert"
        )
    }

    private func loadSubPages() {
        let slotPage = MKBXTSlotController()
        slotPage.tabBarItem.title = "SLOT"
        slotPage.tabBarItem.image = bxtImage("bxt_slotTabBarItemUnselected.png")
        slotPage.tabBarItem.selectedImage = bxtImage("bxt_slotTabBarItemSelected.png")
        let slotNav = MKSwiftBaseNavigationController(rootViewController: slotPage)

        let settingPage = MKBXTSettingController()
        settingPage.tabBarItem.title = "SETTING"
        settingPage.tabBarItem.image = bxtImage("bxt_settingTabBarItemUnselected.png")
        settingPage.tabBarItem.selectedImage = bxtImage("bxt_settingTabBarItemSelected.png")
        let settingNav = MKSwiftBaseNavigationController(rootViewController: settingPage)

        let devicePage = MKBXTDeviceInfoController()
        devicePage.tabBarItem.title = "DEVICE"
        devicePage.tabBarItem.image = bxtImage("bxt_deviceTabBarItemUnselected.png")
        devicePage.tabBarItem.selectedImage = bxtImage("bxt_deviceTabBarItemSelected.png")
        let deviceNav = MKSwiftBaseNavigationController(rootViewController: devicePage)

        viewControllers = [slotNav, settingNav, deviceNav]
    }
}
