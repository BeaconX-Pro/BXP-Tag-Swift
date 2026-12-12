import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTSlotParamCellModel: NSObject {
    public var cellType: MKBXTSlotType = .tlm
    public var interval: String = ""
    public var advDuration: String = ""
    public var standbyDuration: String = ""
    public var rssi: Int = 0
    public var txPower: Int = 0
    public override init() { super.init() }
}

public protocol MKBXTSlotParamCellDelegate: AnyObject {
    func bxt_slotParam_advIntervalChanged(_ interval: String)
    func bxt_slotParam_advDurationChanged(_ duration: String)
    func bxt_slotParam_standbyDurationChanged(_ duration: String)
    func bxt_slotParam_rssiChanged(_ rssi: Int)
    func bxt_slotParam_txPowerChanged(_ txPower: Int)
}

public final class MKBXTSlotParamCell: MKSwiftBaseCell {
    public var dataModel: MKBXTSlotParamCellModel? {
        didSet { updateContent() }
    }
    public weak var delegate: MKBXTSlotParamCellDelegate?

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBXTSlotParamCell {
        let identifier = "MKBXTSlotParamCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXTSlotParamCell {
            return cell
        }
        return MKBXTSlotParamCell(style: .default, reuseIdentifier: identifier)
    }

    private lazy var backView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.masksToBounds = true
        view.layer.cornerRadius = 8
        return view
    }()

    private lazy var leftIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = bxtImage("bxt_slot_baseParams.png")
        return imageView
    }()

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Parameters"
        return label
    }()

    private lazy var intervalLabel = loadLabel(with: "Adv interval")
    private lazy var intervalUnitLabel = loadLabel(with: "x100ms")
    private lazy var advDurationLabel = loadLabel(with: "Adv duration")
    private lazy var advDurationUnitLabel = loadLabel(with: "s")
    private lazy var standbyDurationLabel = loadLabel(with: "Standby duration")
    private lazy var standbyDurationUnitLabel = loadLabel(with: "s")

    private lazy var intervalField: MKSwiftTextField = {
        let textField = makeTextField(placeholder: "1~100", maxLength: 3)
        textField.textChangedBlock = { [weak self] text in
            self?.delegate?.bxt_slotParam_advIntervalChanged(text)
        }
        return textField
    }()

    private lazy var advDurationField: MKSwiftTextField = {
        let textField = makeTextField(placeholder: "1~65535", maxLength: 5)
        textField.textChangedBlock = { [weak self] text in
            self?.delegate?.bxt_slotParam_advDurationChanged(text)
        }
        return textField
    }()

    private lazy var standbyDurationField: MKSwiftTextField = {
        let textField = makeTextField(placeholder: "0~65535", maxLength: 5)
        textField.textChangedBlock = { [weak self] text in
            self?.delegate?.bxt_slotParam_standbyDurationChanged(text)
        }
        return textField
    }()

    private lazy var rssiLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        return label
    }()

    private lazy var rssiSlider: MKSwiftSlider = {
        let slider = MKSwiftSlider()
        slider.maximumValue = 0
        slider.minimumValue = -100
        slider.addTarget(self, action: #selector(rssiSliderValueChanged), for: .valueChanged)
        return slider
    }()

    private lazy var rssiValueLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(11)
        return label
    }()

    private lazy var txPowerLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.attributedText = MKSwiftUIAdaptor.createAttributedString(
            strings: ["Tx power", "   (-20,-16,-12,-8,-4,0,+3,+4，+6)"],
            fonts: [MKFont.font(13), MKFont.font(12)],
            colors: [MKColor.defaultText, UIColor(red: 223 / 255.0, green: 223 / 255.0, blue: 223 / 255.0, alpha: 1)])
        return label
    }()

    private lazy var txPowerSlider: MKSwiftSlider = {
        let slider = MKSwiftSlider()
        slider.maximumValue = 8
        slider.minimumValue = 0
        slider.value = 0
        slider.addTarget(self, action: #selector(txPowerSliderValueChanged), for: .valueChanged)
        return slider
    }()

    private lazy var txPowerValueLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(11)
        return label
    }()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func rssiSliderValueChanged() {
        var value = String(format: "%.f", rssiSlider.value)
        if value == "-0" { value = "0" }
        rssiValueLabel.text = value + "dBm"
        delegate?.bxt_slotParam_rssiChanged(Int(value) ?? 0)
    }

    @objc private func txPowerSliderValueChanged() {
        let value = String(format: "%.f", txPowerSlider.value)
        let txPower = Int(value) ?? 0
        txPowerValueLabel.text = txPowerValueText(txPower)
        delegate?.bxt_slotParam_txPowerChanged(txPower)
    }

    private func updateContent() {
        guard let dataModel else { return }
        backView.subviews.forEach { $0.removeFromSuperview() }
        backView.removeFromSuperview()
        guard dataModel.cellType != .null else { return }

        contentView.addSubview(backView)
        backView.snp.remakeConstraints { make in make.edges.equalToSuperview() }

        if dataModel.cellType == .tlm {
            addTLMSubviews()
            intervalField.text = dataModel.interval
            advDurationField.text = dataModel.advDuration
            standbyDurationField.text = dataModel.standbyDuration
            txPowerSlider.value = Float(dataModel.txPower)
            setupTopViews()
            setupTLMSliderUI()
            setNeedsLayout()
            return
        }

        addNormalSubviews()
        setupTopViews()
        setupNormalSliderUI()
        intervalField.text = dataModel.interval
        advDurationField.text = dataModel.advDuration
        standbyDurationField.text = dataModel.standbyDuration
        rssiSlider.value = Float(dataModel.rssi)
        let value = String(format: "%.f", rssiSlider.value)
        rssiValueLabel.text = value + "dBm"
        txPowerSlider.value = Float(dataModel.txPower)
        txPowerValueLabel.text = txPowerValueText(dataModel.txPower)
        updateRssiMsg()
        setNeedsLayout()
    }

    private func addNormalSubviews() {
        backView.addSubview(leftIcon)
        backView.addSubview(msgLabel)
        backView.addSubview(intervalLabel)
        backView.addSubview(intervalField)
        backView.addSubview(intervalUnitLabel)
        backView.addSubview(advDurationLabel)
        backView.addSubview(advDurationField)
        backView.addSubview(advDurationUnitLabel)
        backView.addSubview(standbyDurationLabel)
        backView.addSubview(standbyDurationField)
        backView.addSubview(standbyDurationUnitLabel)
        backView.addSubview(rssiLabel)
        backView.addSubview(rssiSlider)
        backView.addSubview(rssiValueLabel)
        backView.addSubview(txPowerLabel)
        backView.addSubview(txPowerSlider)
        backView.addSubview(txPowerValueLabel)
    }

    private func addTLMSubviews() {
        backView.addSubview(leftIcon)
        backView.addSubview(msgLabel)
        backView.addSubview(intervalLabel)
        backView.addSubview(intervalField)
        backView.addSubview(intervalUnitLabel)
        backView.addSubview(advDurationLabel)
        backView.addSubview(advDurationField)
        backView.addSubview(advDurationUnitLabel)
        backView.addSubview(standbyDurationLabel)
        backView.addSubview(standbyDurationField)
        backView.addSubview(standbyDurationUnitLabel)
        backView.addSubview(txPowerLabel)
        backView.addSubview(txPowerSlider)
        backView.addSubview(txPowerValueLabel)
    }

    private func setupTopViews() {
        leftIcon.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.height.equalTo(22)
            make.top.equalTo(10)
        }
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(leftIcon.snp.right).offset(15)
            make.right.equalTo(-15)
            make.centerY.equalTo(leftIcon)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        intervalUnitLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(50)
            make.centerY.equalTo(intervalField)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        intervalField.snp.remakeConstraints { make in
            make.right.equalTo(intervalUnitLabel.snp.left).offset(-5)
            make.width.equalTo(60)
            make.top.equalTo(leftIcon.snp.bottom).offset(10)
            make.height.equalTo(25)
        }
        intervalLabel.snp.remakeConstraints { make in
            make.left.equalTo(leftIcon)
            make.right.equalTo(intervalField.snp.left).offset(-10)
            make.centerY.equalTo(intervalField)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        advDurationUnitLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(50)
            make.centerY.equalTo(advDurationField)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        advDurationField.snp.remakeConstraints { make in
            make.right.equalTo(advDurationUnitLabel.snp.left).offset(-5)
            make.width.equalTo(60)
            make.top.equalTo(intervalField.snp.bottom).offset(10)
            make.height.equalTo(25)
        }
        advDurationLabel.snp.remakeConstraints { make in
            make.left.equalTo(leftIcon)
            make.right.equalTo(advDurationField.snp.left).offset(-10)
            make.centerY.equalTo(advDurationField)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        standbyDurationUnitLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(50)
            make.centerY.equalTo(standbyDurationField)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        standbyDurationField.snp.remakeConstraints { make in
            make.right.equalTo(standbyDurationUnitLabel.snp.left).offset(-5)
            make.width.equalTo(60)
            make.top.equalTo(advDurationField.snp.bottom).offset(10)
            make.height.equalTo(25)
        }
        standbyDurationLabel.snp.remakeConstraints { make in
            make.left.equalTo(leftIcon)
            make.right.equalTo(standbyDurationField.snp.left).offset(-10)
            make.centerY.equalTo(standbyDurationField)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    private func setupTLMSliderUI() {
        txPowerLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.top.equalTo(standbyDurationField.snp.bottom).offset(15)
            make.right.equalTo(-15)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        txPowerSlider.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(txPowerValueLabel.snp.left).offset(-5)
            make.top.equalTo(txPowerLabel.snp.bottom).offset(5)
            make.height.equalTo(10)
        }
        txPowerValueLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(60)
            make.centerY.equalTo(txPowerSlider)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    private func setupNormalSliderUI() {
        rssiLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.top.equalTo(standbyDurationField.snp.bottom).offset(15)
            make.right.equalTo(-15)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        rssiSlider.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(rssiValueLabel.snp.left).offset(-5)
            make.top.equalTo(rssiLabel.snp.bottom).offset(5)
            make.height.equalTo(10)
        }
        rssiValueLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(60)
            make.centerY.equalTo(rssiSlider)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        txPowerLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.top.equalTo(rssiSlider.snp.bottom).offset(15)
            make.right.equalTo(-15)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        txPowerSlider.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(txPowerValueLabel.snp.left).offset(-5)
            make.top.equalTo(txPowerLabel.snp.bottom).offset(5)
            make.height.equalTo(10)
        }
        txPowerValueLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(60)
            make.centerY.equalTo(txPowerSlider)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    private func updateRssiMsg() {
        guard let dataModel, dataModel.cellType != .null, dataModel.cellType != .tlm else { return }
        let title: String
        switch dataModel.cellType {
        case .uid, .url: title = "RSSI@0m"
        case .beacon: title = "RSSI@1m"
        case .tagInfo: title = "Ranging data"
        default: return
        }
        rssiLabel.attributedText = MKSwiftUIAdaptor.createAttributedString(
            strings: [title, "   (-100dBm ~ 0dBm)"],
            fonts: [MKFont.font(13), MKFont.font(12)],
            colors: [MKColor.defaultText, UIColor(red: 223 / 255.0, green: 223 / 255.0, blue: 223 / 255.0, alpha: 1)])
    }

    private func txPowerValueText(_ value: Int) -> String {
        switch value {
        case 0: return "-20dBm"
        case 1: return "-16dBm"
        case 2: return "-12dBm"
        case 3: return "-8dBm"
        case 4: return "-4dBm"
        case 5: return "0dBm"
        case 6: return "3dBm"
        case 7: return "4dBm"
        default: return "6dBm"
        }
    }

    private func loadLabel(with msg: String) -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(12)
        label.text = msg
        return label
    }

    private func makeTextField(placeholder: String, maxLength: Int) -> MKSwiftTextField {
        let textField = MKSwiftTextField(textFieldType: .realNumberOnly)
        textField.placeholder = placeholder
        textField.maxLength = maxLength
        textField.font = MKFont.font(12)
        textField.textColor = MKColor.defaultText
        textField.layer.masksToBounds = true
        textField.layer.borderWidth = 0.5
        textField.layer.borderColor = MKColor.line.cgColor
        textField.layer.cornerRadius = 6
        return textField
    }
}
