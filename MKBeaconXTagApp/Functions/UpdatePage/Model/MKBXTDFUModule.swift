import Foundation
@preconcurrency import CoreBluetooth

private enum MKBXTOTAProcess {
    case start
    case reconnect
    case updating
    case complete
}

public final class MKBXTDFUModule: NSObject, @unchecked Sendable {
    private static let byteAlignment = 4
    private static let byteAlignmentPadding: [UInt8] = [0xFF, 0xFF, 0xFF, 0xFF]
    private static let initiateDFUData: UInt8 = 0x00
    private static let terminateFirmwareUpdateData: UInt8 = 0x03
    private static let maxMTULength = 100

    private var peripheral: CBPeripheral?
    private var sucBlock: (() -> Void)?
    private var failedBlock: ((Error) -> Void)?
    private var location = 0
    private var length = MKBXTDFUModule.maxMTULength
    private var fileData: Data?
    private var otaProcess: MKBXTOTAProcess = .start

    deinit {
        NSLog("MKBXTDFUModule销毁")
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func deviceConnectTypeChanged() {
        if MKBXTCentralManager.shared.connectStatus != .connected && otaProcess != .complete {
            operationFailedBlockWithMsg("Dfu Failed!", block: failedBlock)
        }
    }

    public func updateWithFileUrl(_ url: String,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        guard !url.isEmpty else {
            operationFailedBlockWithMsg("The url is invalid!", block: failedBlock)
            return
        }
        guard let zipData = try? Data(contentsOf: URL(fileURLWithPath: url)) else {
            operationFailedBlockWithMsg("Dfu upgrade failure!", block: failedBlock)
            return
        }
        guard MKBXTCentralManager.shared.connectStatus == .connected else {
            operationFailedBlockWithMsg("Device is disconnected!", block: failedBlock)
            return
        }
        guard let otaControl = MKBXTCentralManager.shared.otaContralCharacteristic() else {
            operationFailedBlockWithMsg("The current device does not support OTA", block: failedBlock)
            return
        }

        fileData = nil
        fileData = zipData
        self.sucBlock = nil
        self.sucBlock = sucBlock
        self.failedBlock = nil
        self.failedBlock = failedBlock
        peripheral = MKBXTCentralManager.shared.peripheral()
        location = 0
        length = Self.maxMTULength
        MKBXTCentralManager.shared.addCharacteristicWriteBlock(nil)
        otaProcess = .reconnect
        writeSingleByteValue(Self.initiateDFUData, toCharacteristic: otaControl)

        MKBXTCentralManager.shared.addCharacteristicWriteBlock { [weak self] peripheral, characteristic, error in
            guard let self else { return }
            if let error {
                runOnMain {
                    self.failedBlock?(error)
                }
                return
            }
            self.peripheral(peripheral, didWriteValueForCharacteristic: characteristic)
        }
    }

    private func peripheral(_ peripheral: CBPeripheral,
                            didWriteValueForCharacteristic characteristic: CBCharacteristic) {
        let otaControl = MKBXTCentralManager.shared.otaContralCharacteristic()
        let otaData = MKBXTCentralManager.shared.otaDataCharacteristic()

        if characteristic == otaControl {
            if otaProcess == .reconnect {
                if let otaData {
                    NotificationCenter.default.addObserver(
                        self,
                        selector: #selector(deviceConnectTypeChanged),
                        name: .mk_bxt_peripheralConnectStateChanged,
                        object: nil
                    )
                    writeFileDataToCharacteristic(otaData)
                    return
                }
                reconnectDevice()
                return
            }
            if otaProcess == .updating {
                if let otaData {
                    writeFileDataToCharacteristic(otaData)
                }
                return
            }
            if otaProcess == .complete {
                runOnMain {
                    self.sucBlock?()
                }
                return
            }
            return
        }

        if characteristic == otaData {
            guard let fileData else { return }
            if location < fileData.count {
                NSLog("发送中")
                writeFileDataToCharacteristic(characteristic)
                return
            }
            NSLog("发送最后一帧升级数据")
            otaProcess = .complete
            if let otaControl {
                writeSingleByteValue(Self.terminateFirmwareUpdateData, toCharacteristic: otaControl)
            }
        }
    }

    private func startDFUProcess() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(deviceConnectTypeChanged),
            name: .mk_bxt_peripheralConnectStateChanged,
            object: nil
        )
        if let otaControl = MKBXTCentralManager.shared.otaContralCharacteristic() {
            writeSingleByteValue(Self.initiateDFUData, toCharacteristic: otaControl)
        }
    }

    private func reconnectDevice() {
        MKBXTCentralManager.shared.disconnect()
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) { [weak self] in
            guard let self, let peripheral = self.peripheral else { return }
            MKBXTCentralManager.shared.connect(peripheral: peripheral, sucBlock: { [weak self] _ in
                guard let self else { return }
                self.otaProcess = .updating
                self.startDFUProcess()
            }, failedBlock: { [weak self] error in
                self?.failedBlock?(error)
            })
        }
    }

    private func writeFileDataToCharacteristic(_ characteristic: CBCharacteristic) {
        guard let fileData else { return }
        let data: Data
        if location + length > fileData.count {
            let currentLength = fileData.count - location
            var mutableData = fileData.subdata(in: location..<(location + currentLength))
            let lengthPastByteAlignmentBoundary = currentLength % Self.byteAlignment
            if lengthPastByteAlignmentBoundary > 0 {
                let requiredAdditionalLength = Self.byteAlignment - lengthPastByteAlignmentBoundary
                mutableData.append(contentsOf: Self.byteAlignmentPadding.prefix(requiredAdditionalLength))
            }
            data = mutableData
            location += currentLength
        } else {
            data = fileData.subdata(in: location..<(location + length))
            location += length
        }
        peripheral?.writeValue(data, for: characteristic, type: .withResponse)
    }

    private func writeSingleByteValue(_ value: UInt8, toCharacteristic characteristic: CBCharacteristic) {
        MKBXTCentralManager.shared.peripheral()?.writeValue(
            Data([value]),
            for: characteristic,
            type: .withResponse
        )
    }

    private func runOnMain(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }

    private func operationFailedBlockWithMsg(_ msg: String, block: ((Error) -> Void)?) {
        runOnMain {
            let error = NSError(
                domain: "com.moko.ota",
                code: -999,
                userInfo: ["errorInfo": msg]
            )
            block?(error)
        }
    }
}
