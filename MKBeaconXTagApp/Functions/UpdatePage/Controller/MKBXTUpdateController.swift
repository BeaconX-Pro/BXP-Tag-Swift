import UIKit
import UniformTypeIdentifiers
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTUpdateController: MKSwiftBaseViewController {
    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .white
        tableView.delegate = self
        tableView.dataSource = self
        tableView.tableHeaderView = tableHeader()
        return tableView
    }()

    private var dataList: [MKSwiftNormalTextCellModel] = []
    private let dfuModule = MKBXTDFUModule()
    private var monitorQueue: DispatchQueue?
    private var monitorSource: DispatchSourceFileSystemObject?

    deinit {
        NSLog("MKBXTUpdateController销毁")
        monitorSource?.cancel()
    }

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = false
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadFileList()
        startMonitoringDFUFiles()
    }

    @objc private func selectBtnPressed() {
        let documentPicker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.data])
        documentPicker.delegate = self
        documentPicker.allowsMultipleSelection = false
        present(documentPicker, animated: true)
    }

    private func startDFUWithFilePath(_ filePath: String) {
        guard !filePath.isEmpty else {
            view.showCentralToast("Firmware cannot be empty!")
            return
        }
        NotificationCenter.default.post(
            name: Notification.Name("mk_bxt_startDfuProcessNotification"),
            object: nil
        )
        leftButton.isEnabled = false
        MKSwiftHudManager.shared.showHUD(with: "Waiting...", in: view, isPenetration: false)
        dfuModule.updateWithFileUrl(filePath, sucBlock: { [weak self] in
            guard let self else { return }
            MKSwiftHudManager.shared.showHUD(
                with: "Update firmware successfully!",
                in: self.view,
                isPenetration: false
            )
            self.perform(#selector(self.updateComplete), with: nil, afterDelay: 3)
        }, failedBlock: { [weak self] _ in
            guard let self else { return }
            MKSwiftHudManager.shared.showHUD(
                with: "Opps!DFU Failed. Please try again!",
                in: self.view,
                isPenetration: false
            )
            self.perform(#selector(self.updateComplete), with: nil, afterDelay: 1)
        })
    }

    @objc private func updateComplete() {
        leftButton.isEnabled = true
        MKSwiftHudManager.shared.hide()
        MKBXTCentralManager.sharedDealloc()
        NotificationCenter.default.post(
            name: Notification.Name("mk_bxt_centralDeallocNotification"),
            object: nil
        )
        navigationController?.popToRootViewController(animated: true)
    }

    private func startMonitoringDFUFiles() {
        let directoryPath = NSSearchPathForDirectoriesInDomains(
            .documentDirectory,
            .userDomainMask,
            true
        ).last ?? ""
        let filedes = open((directoryPath as NSString).fileSystemRepresentation, O_EVTONLY)
        guard filedes >= 0 else { return }

        let queue = DispatchQueue(label: "ZFileMonitorQueue")
        monitorQueue = queue
        let source = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: filedes,
            eventMask: .write,
            queue: queue
        )
        source.setEventHandler { [weak self] in
            DispatchQueue.main.async {
                self?.loadFileList()
            }
        }
        source.setCancelHandler {
            close(filedes)
        }
        monitorSource = source
        source.resume()
    }

    private func currentFileList() -> [String] {
        let document = NSSearchPathForDirectoriesInDomains(
            .documentDirectory,
            .userDomainMask,
            true
        ).last ?? ""
        return (try? FileManager.default.contentsOfDirectory(atPath: document)) ?? []
    }

    private func loadFileList() {
        let list = currentFileList()
        guard !list.isEmpty else { return }
        dataList.removeAll()
        for fileName in list {
            let model = MKSwiftNormalTextCellModel()
            model.leftMsg = fileName
            dataList.append(model)
        }
        tableView.reloadData()
    }

    private func loadSubViews() {
        defaultTitle = "OTA"
        rightButton.isHidden = true
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }

    private func tableHeader() -> UIView {
        let headerView = UIView(frame: CGRect(x: 0, y: 0, width: MKScreen.width, height: 60))
        headerView.backgroundColor = .white
        let selectButton = MKSwiftUIAdaptor.createRoundedButton(
            title: "Select Firmware",
            target: self,
            action: #selector(selectBtnPressed)
        )
        selectButton.frame = CGRect(
            x: (MKScreen.width - 200) / 2,
            y: 10,
            width: 200,
            height: 40
        )
        headerView.addSubview(selectButton)
        return headerView
    }
}

extension MKBXTUpdateController: UITableViewDelegate, UITableViewDataSource {
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        dataList[indexPath.row].cellHeightWithContentWidth(MKScreen.width)
    }

    public func tableView(_ tableView: UITableView,
                          cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        return cell
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let firmwareModel = dataList[indexPath.row]
        guard !firmwareModel.leftMsg.isEmpty else {
            view.showCentralToast("Firmware cannot be empty!")
            return
        }
        let document = NSSearchPathForDirectoriesInDomains(
            .documentDirectory,
            .userDomainMask,
            true
        ).last ?? ""
        let filePath = (document as NSString).appendingPathComponent(firmwareModel.leftMsg)
        startDFUWithFilePath(filePath)
    }
}

extension MKBXTUpdateController: UIDocumentPickerDelegate {
    public func documentPicker(_ controller: UIDocumentPickerViewController,
                               didPickDocumentsAt urls: [URL]) {
        guard let sourceURL = urls.first else { return }
        let documentDir = NSSearchPathForDirectoriesInDomains(
            .documentDirectory,
            .userDomainMask,
            true
        ).last ?? ""
        let fileName = sourceURL.lastPathComponent
        let destPath = (documentDir as NSString).appendingPathComponent(fileName)

        let fileManager = FileManager.default
        if fileManager.fileExists(atPath: destPath) {
            try? fileManager.removeItem(atPath: destPath)
        }

        var success = false
        if sourceURL.startAccessingSecurityScopedResource() {
            do {
                try fileManager.copyItem(at: sourceURL, to: URL(fileURLWithPath: destPath))
                success = true
            } catch {
                success = false
            }
            sourceURL.stopAccessingSecurityScopedResource()
        }

        if success {
            startDFUWithFilePath(destPath)
        } else {
            view.showCentralToast("Failed to import firmware file!")
        }
    }

    public func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    }
}
