import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTSlotTriggerCellModel: NSObject {
    public var isOn: Bool = false
    public var triggerType: Int = 0
    public var motionStart: Bool = false
    public var motionStartInterval: String = ""
    public var motionStartStaticInterval: String = ""
    public var motionStopStaticInterval: String = ""
    public var magneticStart: Bool = false
    public var magneticInterval: String = ""
    public var enableTypeButton: Bool = false
    public override init() { super.init() }
}

public protocol MKBXTSlotTriggerCellDelegate: AnyObject {
    func bxt_trigger_statusChanged(_ isOn: Bool)
    func bxt_trigger_triggerTypeChanged(_ triggerType: Int)
    func bxt_trigger_motion_startStatusChanged(_ start: Bool)
    func bxt_trigger_motion_startIntervalChanged(_ startInterval: String)
    func bxt_trigger_motion_startStaticIntervalChanged(_ staticInterval: String)
    func bxt_trigger_motion_stopStaticIntervalChanged(_ staticInterval: String)
    func bxt_trigger_magnetic_startStatusChanged(_ start: Bool)
    func bxt_trigger_magnetic_startIntervalChanged(_ startInterval: String)
}

public final class MKBXTSlotTriggerCell: MKSwiftBaseCell {
    public var dataModel: MKBXTSlotTriggerCellModel? {
        didSet { updateContent() }
    }
    public weak var delegate: MKBXTSlotTriggerCellDelegate?

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBXTSlotTriggerCell {
        let identifier = "MKBXTSlotTriggerCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXTSlotTriggerCell {
            return cell
        }
        return MKBXTSlotTriggerCell(style: .default, reuseIdentifier: "")
    }

    private let typeList = ["Magnetic detection", "Motion detection"]

    private lazy var backView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.masksToBounds = true
        view.layer.cornerRadius = 8
        return view
    }()

    private lazy var icon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = bxtImage("bxt_slotParamsTriggerIcon.png")
        return imageView
    }()

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Trigger"
        return label
    }()

    private lazy var switchButton: UIButton = {
        let button = UIButton(type: .custom)
        button.addTarget(self, action: #selector(switchButtonPressed), for: .touchUpInside)
        return button
    }()

    private lazy var triggerTypeLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Trigger type"
        return label
    }()

    private lazy var typeButton: UIButton = {
        let button = MKSwiftUIAdaptor.createRoundedButton(title: "Motion detection",
                                                          target: self,
                                                          action: #selector(typeButtonPressed))
        button.titleLabel?.font = MKFont.font(12)
        return button
    }()

    private lazy var motionView: MKBXTSlotMotionDetectionView = {
        let view = MKBXTSlotMotionDetectionView()
        view.delegate = self
        return view
    }()

    private lazy var motionModel: MKBXTSlotMotionDetectionViewModel = {
        let model = MKBXTSlotMotionDetectionViewModel()
        model.start = true
        model.startAdvInterval = "50"
        model.startStaticInterval = "30"
        model.stopStaticInterval = "30"
        return model
    }()

    private lazy var magneticView: MKBXTSlotMagneticDetectionView = {
        let view = MKBXTSlotMagneticDetectionView()
        view.delegate = self
        return view
    }()

    private lazy var magneticModel: MKBXTSlotMagneticDetectionViewModel = {
        let model = MKBXTSlotMagneticDetectionViewModel()
        model.start = true
        model.startAdvInterval = "50"
        return model
    }()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(backView)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    public override func layoutSubviews() {
        super.layoutSubviews()
        backView.snp.remakeConstraints { make in
            make.left.equalTo(5)
            make.right.equalTo(-5)
            make.top.equalTo(5)
            make.bottom.equalTo(-5)
        }
    }

    @objc private func switchButtonPressed() {
        let isOn = !switchButton.isSelected
        dataModel?.isOn = isOn
        delegate?.bxt_trigger_statusChanged(isOn)
    }

    @objc private func typeButtonPressed() {
        let index = typeList.firstIndex(of: typeButton.titleLabel?.text ?? "") ?? 0
        let picker = MKSwiftPickerView()
        picker.showPickView(with: typeList, selectedRow: index) { [weak self] row in
            self?.triggerTypeChanged(row)
        }
    }

    private func updateContent() {
        guard let dataModel else { return }
        typeButton.isEnabled = dataModel.enableTypeButton
        switchButton.isSelected = dataModel.isOn
        let switchIcon = dataModel.isOn ? "bxt_switchSelectedIcon.png" : "bxt_switchUnselectedIcon.png"
        switchButton.setImage(bxtImage(switchIcon), for: .normal)
        backView.subviews.forEach { $0.removeFromSuperview() }
        addTopViews()
        guard dataModel.isOn else {
            setupTriggerClose()
            setNeedsLayout()
            return
        }

        addBottomView()
        if dataModel.triggerType == 0 {
            typeButton.setTitle(typeList[1], for: .normal)
            motionView.isHidden = false
            magneticView.isHidden = true
            motionModel.start = dataModel.motionStart
            motionModel.startAdvInterval = dataModel.motionStartInterval
            motionModel.startStaticInterval = dataModel.motionStartStaticInterval
            motionModel.stopStaticInterval = dataModel.motionStopStaticInterval
            motionView.dataModel = motionModel
        } else {
            typeButton.setTitle(typeList[0], for: .normal)
            motionView.isHidden = true
            magneticView.isHidden = false
            magneticModel.start = dataModel.magneticStart
            magneticModel.startAdvInterval = dataModel.magneticInterval
            magneticView.dataModel = magneticModel
        }
        setupTriggerOpen()
        setNeedsLayout()
    }

    private func triggerTypeChanged(_ currentRow: Int) {
        typeButton.setTitle(typeList[currentRow], for: .normal)
        var type = 0
        if currentRow == 0 { type = 1 }
        if currentRow == 1 {
            motionView.dataModel = motionModel
        } else {
            magneticView.dataModel = magneticModel
        }
        motionView.isHidden = currentRow == 0
        magneticView.isHidden = currentRow == 1
        delegate?.bxt_trigger_triggerTypeChanged(type)
    }

    private func addTopViews() {
        backView.addSubview(icon)
        backView.addSubview(msgLabel)
        backView.addSubview(switchButton)
    }

    private func setupTriggerClose() {
        icon.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.height.equalTo(25)
            make.centerY.equalTo(backView)
        }
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(icon.snp.right).offset(10)
            make.width.equalTo(100)
            make.centerY.equalTo(backView)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        switchButton.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(40)
            make.centerY.equalTo(backView)
            make.height.equalTo(30)
        }
    }

    private func addBottomView() {
        backView.addSubview(triggerTypeLabel)
        backView.addSubview(typeButton)
        backView.addSubview(motionView)
        backView.addSubview(magneticView)
    }

    private func setupTriggerOpen() {
        icon.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.height.equalTo(25)
            make.centerY.equalTo(switchButton)
        }
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(icon.snp.right).offset(10)
            make.width.equalTo(100)
            make.centerY.equalTo(switchButton)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        switchButton.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(40)
            make.top.equalTo(10)
            make.height.equalTo(30)
        }
        triggerTypeLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(typeButton.snp.left).offset(-15)
            make.centerY.equalTo(typeButton)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        typeButton.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(120)
            make.top.equalTo(switchButton.snp.bottom).offset(15)
            make.height.equalTo(30)
        }
        motionView.snp.remakeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(typeButton.snp.bottom).offset(10)
            make.bottom.equalTo(-5)
        }
        magneticView.snp.remakeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(typeButton.snp.bottom).offset(10)
            make.bottom.equalTo(-5)
        }
    }
}

extension MKBXTSlotTriggerCell: @MainActor MKBXTSlotMotionDetectionViewDelegate, @MainActor MKBXTSlotMagneticDetectionViewDelegate {
    public func bxt_motionDetectionView_startChanged(_ start: Bool) {
        dataModel?.motionStart = start
        motionModel.start = start
        motionView.dataModel = motionModel
        delegate?.bxt_trigger_motion_startStatusChanged(start)
    }

    public func bxt_motionDetectionView_startAdvIntervalChanged(_ startInterval: String) {
        dataModel?.motionStartInterval = startInterval
        motionModel.startAdvInterval = startInterval
        motionView.dataModel = motionModel
        delegate?.bxt_trigger_motion_startIntervalChanged(startInterval)
    }

    public func bxt_motionDetectionView_startStaticIntervalChanged(_ staticInterval: String) {
        dataModel?.motionStartStaticInterval = staticInterval
        motionModel.startStaticInterval = staticInterval
        motionView.dataModel = motionModel
        delegate?.bxt_trigger_motion_startStaticIntervalChanged(staticInterval)
    }

    public func bxt_motionDetectionView_stopStaticIntervalChanged(_ staticInterval: String) {
        dataModel?.motionStopStaticInterval = staticInterval
        motionModel.stopStaticInterval = staticInterval
        motionView.dataModel = motionModel
        delegate?.bxt_trigger_motion_stopStaticIntervalChanged(staticInterval)
    }

    public func bxt_magneticDetectionView_startChanged(_ start: Bool) {
        dataModel?.magneticStart = start
        magneticModel.start = start
        magneticView.dataModel = magneticModel
        delegate?.bxt_trigger_magnetic_startStatusChanged(start)
    }

    public func bxt_magneticDetectionView_startAdvIntervalChanged(_ startInterval: String) {
        dataModel?.magneticInterval = startInterval
        magneticModel.startAdvInterval = startInterval
        magneticView.dataModel = magneticModel
        delegate?.bxt_trigger_magnetic_startIntervalChanged(startInterval)
    }
}
