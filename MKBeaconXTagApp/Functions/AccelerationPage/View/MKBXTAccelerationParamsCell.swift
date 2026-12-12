import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTAccelerationParamsCellModel: NSObject {
    /// LIS3DH / LIS2DH: 0, STK8328: 1
    public var threeAccType: Int = 0
    /// 0:1hz, 1:10hz, 2:25hz, 3:50hz, 4:100hz
    public var samplingRate: Int = 0
    /// 0:±2g, 1:±4g, 2:±8g, 3:±16g
    public var scale: Int = 0
    public var threshold: String = ""

    public override init() {
        super.init()
    }
}

public protocol MKBXTAccelerationParamsCellDelegate: AnyObject {
    func bxt_accelerationParamsScaleChanged(_ scale: Int)
    func bxt_accelerationParamsSamplingRateChanged(_ samplingRate: Int)
    func bxt_accelerationMotionThresholdChanged(_ threshold: String)
}

public final class MKBXTAccelerationParamsCell: MKSwiftBaseCell {
    public weak var delegate: MKBXTAccelerationParamsCellDelegate?
    public var dataModel: MKBXTAccelerationParamsCellModel? {
        didSet { updateContent() }
    }

    private lazy var backView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.masksToBounds = true
        view.layer.cornerRadius = 8
        return view
    }()

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Sensor parameters"
        return label
    }()

    private lazy var scaleLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(13)
        label.text = "Full-scale"
        return label
    }()

    private lazy var scaleButton: UIButton = {
        let button = UIButton(type: .custom)
        button.titleLabel?.font = MKFont.font(12)
        button.setTitleColor(MKColor.defaultText, for: .normal)
        button.addTarget(self, action: #selector(scaleButtonPressed), for: .touchUpInside)
        button.layer.masksToBounds = true
        button.layer.borderColor = MKColor.navBar.cgColor
        button.layer.borderWidth = 0.5
        button.layer.cornerRadius = 6
        return button
    }()

    private let scaleList = ["±2g", "±4g", "±8g", "±16g"]

    private lazy var sampleRateLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(13)
        label.text = "Sampling rate"
        return label
    }()

    private lazy var sampleRateButton: UIButton = {
        let button = UIButton(type: .custom)
        button.titleLabel?.font = MKFont.font(12)
        button.setTitleColor(MKColor.defaultText, for: .normal)
        button.addTarget(self, action: #selector(sampleRateButtonPressed), for: .touchUpInside)
        button.layer.masksToBounds = true
        button.layer.borderColor = MKColor.navBar.cgColor
        button.layer.borderWidth = 0.5
        button.layer.cornerRadius = 6
        return button
    }()

    private let sampleRateList = ["1hz", "10hz", "25hz", "50hz", "100hz"]

    private lazy var thresholdLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(13)
        label.text = "Motion threshold"
        return label
    }()

    private lazy var textField: MKSwiftTextField = {
        let textField = MKSwiftUIAdaptor.createTextField(text: "",
                                                          placeholder: "1~255",
                                                          textType: .realNumberOnly)
        textField.maxLength = 3
        textField.textChangedBlock = { [weak self] text in
            self?.delegate?.bxt_accelerationMotionThresholdChanged(text)
        }
        return textField
    }()

    private lazy var thresholdUnitLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(12)
        label.textAlignment = .left
        label.text = "x3.91mg"
        return label
    }()

    private var currentScale: Int = 0

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(backView)
        backView.addSubview(msgLabel)
        backView.addSubview(scaleLabel)
        backView.addSubview(scaleButton)
        backView.addSubview(sampleRateLabel)
        backView.addSubview(sampleRateButton)
        backView.addSubview(thresholdLabel)
        backView.addSubview(textField)
        backView.addSubview(thresholdUnitLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public static func initCellWithTableView(_ tableView: UITableView) -> MKBXTAccelerationParamsCell {
        let identifier = "MKBXTAccelerationParamsCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXTAccelerationParamsCell {
            return cell
        }
        return MKBXTAccelerationParamsCell(style: .default, reuseIdentifier: identifier)
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        backView.snp.remakeConstraints { make in
            make.edges.equalTo(contentView)
        }
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(5)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        scaleLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(120)
            make.centerY.equalTo(scaleButton)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        scaleButton.snp.remakeConstraints { make in
            make.right.equalTo(textField)
            make.width.equalTo(50)
            make.top.equalTo(msgLabel.snp.bottom).offset(10)
            make.height.equalTo(30)
        }
        sampleRateLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(120)
            make.centerY.equalTo(sampleRateButton)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        sampleRateButton.snp.remakeConstraints { make in
            make.right.equalTo(textField)
            make.width.equalTo(50)
            make.top.equalTo(scaleButton.snp.bottom).offset(10)
            make.height.equalTo(30)
        }
        thresholdLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(120)
            make.centerY.equalTo(textField)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        textField.snp.remakeConstraints { make in
            make.right.equalTo(thresholdUnitLabel.snp.left).offset(-5)
            make.width.equalTo(50)
            make.top.equalTo(sampleRateButton.snp.bottom).offset(10)
            make.height.equalTo(35)
        }
        thresholdUnitLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(70)
            make.centerY.equalTo(textField)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    @objc private func scaleButtonPressed() {
        let title = scaleButton.title(for: .normal) ?? ""
        let index = scaleList.firstIndex(of: title) ?? 0
        let pickerView = MKSwiftPickerView()
        pickerView.showPickView(with: scaleList, selectedRow: index) { [weak self] currentRow in
            guard let self = self else { return }
            self.currentScale = currentRow
            self.scaleButton.setTitle(self.scaleList[currentRow], for: .normal)
            self.updateThresholdUnit()
            self.delegate?.bxt_accelerationParamsScaleChanged(currentRow)
        }
    }

    @objc private func sampleRateButtonPressed() {
        let title = sampleRateButton.title(for: .normal) ?? ""
        let index = sampleRateList.firstIndex(of: title) ?? 0
        let pickerView = MKSwiftPickerView()
        pickerView.showPickView(with: sampleRateList, selectedRow: index) { [weak self] currentRow in
            guard let self = self else { return }
            self.sampleRateButton.setTitle(self.sampleRateList[currentRow], for: .normal)
            self.delegate?.bxt_accelerationParamsSamplingRateChanged(currentRow)
        }
    }

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        scaleButton.setTitle(scaleList[dataModel.scale], for: .normal)
        sampleRateButton.setTitle(sampleRateList[dataModel.samplingRate], for: .normal)
        currentScale = dataModel.scale
        textField.text = dataModel.threshold
        updateThresholdUnit()
    }

    private func updateThresholdUnit() {
        let isLIS = dataModel?.threeAccType == 0
        switch currentScale {
        case 0:
            thresholdUnitLabel.text = isLIS ? "x16mg" : "x3.91mg"
        case 1:
            thresholdUnitLabel.text = isLIS ? "x32mg" : "x7.81mg"
        case 2:
            thresholdUnitLabel.text = isLIS ? "x62mg" : "x15.63mg"
        case 3:
            thresholdUnitLabel.text = isLIS ? "x186mg" : "x31.25mg"
        default:
            break
        }
    }
}
