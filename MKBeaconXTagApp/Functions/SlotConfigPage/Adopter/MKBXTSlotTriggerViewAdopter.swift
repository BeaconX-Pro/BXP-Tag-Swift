import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

private let bxtTriggerTextFieldWidth: CGFloat = 55
private let bxtTriggerTextFieldHeight: CGFloat = 20

private func bxtTriggerTextHeight(_ text: String, font: UIFont, width: CGFloat) -> CGFloat {
    let rect = (text as NSString).boundingRect(with: CGSize(width: width, height: .greatestFiniteMagnitude),
                                                options: [.usesLineFragmentOrigin, .usesFontLeading],
                                                attributes: [.font: font],
                                                context: nil)
    return ceil(rect.height)
}

@MainActor
private func bxtTriggerTextField(placeholder: String) -> MKSwiftTextField {
    let textField = MKSwiftTextField(textFieldType: .realNumberOnly)
    textField.textColor = MKColor.defaultText
    textField.font = MKFont.font(12)
    textField.layer.masksToBounds = true
    textField.layer.borderWidth = 0.5
    textField.layer.borderColor = MKColor.line.cgColor
    textField.layer.cornerRadius = 6
    textField.attributedPlaceholder = MKSwiftUIAdaptor.createAttributedString(
        strings: [placeholder], fonts: [MKFont.font(12)], colors: [MKColor.line])
    textField.maxLength = 5
    return textField
}

public final class MKBXTSlotMotionDetectionStartViewModel: NSObject {
    public var selected: Bool = false
    public var startInterval: String = ""
    public var staticInterval: String = ""
    public override init() { super.init() }
}

public protocol MKBXTSlotMotionDetectionStartViewDelegate: AnyObject {
    func bxt_motionDetectionStartView_startIntervalChanged(_ startInterval: String)
    func bxt_motionDetectionStartView_staticIntervalChanged(_ staticInterval: String)
}

public final class MKBXTSlotMotionDetectionStartView: UIControl {
    public var dataModel: MKBXTSlotMotionDetectionStartViewModel? {
        didSet { updateContent() }
    }
    public weak var delegate: MKBXTSlotMotionDetectionStartViewDelegate?

    private lazy var leftIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = bxtImage("bxt_slotConfigUnselectedIcon.png")
        return imageView
    }()
    private lazy var msgLabel1 = MKBXTSlotTriggerViewAdopter.loadMsgLabel(with: "Start advertising for")
    private lazy var msgLabel2 = MKBXTSlotTriggerViewAdopter.loadMsgLabel(with: "static for")
    private lazy var unitLabel1 = MKBXTSlotTriggerViewAdopter.loadMsgLabel(with: "s after device keep")
    private lazy var unitLabel2 = MKBXTSlotTriggerViewAdopter.loadMsgLabel(with: "s")

    private lazy var textField1: MKSwiftTextField = {
        let textField = bxtTriggerTextField(placeholder: "0~65535")
        textField.textChangedBlock = { [weak self] text in self?.startFieldValueChanged(text) }
        return textField
    }()

    private lazy var textField2: MKSwiftTextField = {
        let textField = bxtTriggerTextField(placeholder: "1~65535")
        textField.textChangedBlock = { [weak self] text in self?.staticFieldValueChanged(text) }
        return textField
    }()

    public override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(leftIcon)
        addSubview(msgLabel1)
        addSubview(textField1)
        addSubview(unitLabel1)
        addSubview(msgLabel2)
        addSubview(textField2)
        addSubview(unitLabel2)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    public override func layoutSubviews() {
        super.layoutSubviews()
        leftIcon.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.height.equalTo(10)
            make.centerY.equalTo(textField1)
        }
        msgLabel1.snp.remakeConstraints { make in
            make.left.equalTo(leftIcon.snp.right).offset(5)
            make.width.equalTo(110)
            make.centerY.equalTo(textField1)
            make.height.equalTo(10)
        }
        textField1.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel1.snp.right).offset(2)
            make.width.equalTo(bxtTriggerTextFieldWidth)
            make.top.equalTo(5)
            make.height.equalTo(bxtTriggerTextFieldHeight)
        }
        unitLabel1.snp.remakeConstraints { make in
            make.left.equalTo(textField1.snp.right).offset(2)
            make.right.equalTo(-15)
            make.centerY.equalTo(textField1)
            make.height.equalTo(10)
        }
        msgLabel2.snp.remakeConstraints { make in
            make.left.equalTo(leftIcon.snp.right).offset(5)
            make.width.equalTo(50)
            make.centerY.equalTo(textField2)
            make.height.equalTo(10)
        }
        textField2.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel2.snp.right).offset(2)
            make.width.equalTo(bxtTriggerTextFieldWidth)
            make.top.equalTo(textField1.snp.bottom).offset(5)
            make.height.equalTo(bxtTriggerTextFieldHeight)
        }
        unitLabel2.snp.remakeConstraints { make in
            make.left.equalTo(textField2.snp.right).offset(2)
            make.width.equalTo(20)
            make.centerY.equalTo(textField2)
            make.height.equalTo(10)
        }
    }

    private func startFieldValueChanged(_ text: String) {
        guard !text.isEmpty else {
            delegate?.bxt_motionDetectionStartView_startIntervalChanged("")
            return
        }
        let value = "\(Int(text) ?? 0)"
        textField1.text = value
        delegate?.bxt_motionDetectionStartView_startIntervalChanged(value)
    }

    private func staticFieldValueChanged(_ text: String) {
        guard !text.isEmpty else {
            delegate?.bxt_motionDetectionStartView_staticIntervalChanged("")
            return
        }
        let value = "\(Int(text) ?? 0)"
        textField2.text = value
        delegate?.bxt_motionDetectionStartView_staticIntervalChanged(value)
    }

    private func updateContent() {
        guard let dataModel else { return }
        leftIcon.image = bxtImage(dataModel.selected ? "bxt_slotConfigSelectedIcon.png" : "bxt_slotConfigUnselectedIcon.png")
        isSelected = dataModel.selected
        textField1.text = dataModel.startInterval
        textField2.text = dataModel.staticInterval
    }
}

public final class MKBXTSlotMotionDetectionStopViewModel: NSObject {
    public var selected: Bool = false
    public var staticInterval: String = ""
    public override init() { super.init() }
}

public protocol MKBXTSlotMotionDetectionStopViewDelegate: AnyObject {
    func bxt_motionDetectionStopView_staticIntervalChanged(_ staticInterval: String)
}

public final class MKBXTSlotMotionDetectionStopView: UIControl {
    public var dataModel: MKBXTSlotMotionDetectionStopViewModel? {
        didSet { updateContent() }
    }
    public weak var delegate: MKBXTSlotMotionDetectionStopViewDelegate?

    private lazy var leftIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = bxtImage("bxt_slotConfigUnselectedIcon.png")
        return imageView
    }()
    private lazy var msgLabel: UILabel = {
        let label = MKBXTSlotTriggerViewAdopter.loadMsgLabel(with: "Stop advertising after device keep static for")
        label.numberOfLines = 0
        return label
    }()
    private lazy var unitLabel = MKBXTSlotTriggerViewAdopter.loadMsgLabel(with: "s")
    private lazy var textField: MKSwiftTextField = {
        let textField = bxtTriggerTextField(placeholder: "1~65535")
        textField.textChangedBlock = { [weak self] text in self?.textFieldValueChanged(text) }
        return textField
    }()

    public override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(leftIcon)
        addSubview(msgLabel)
        addSubview(textField)
        addSubview(unitLabel)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    public override func layoutSubviews() {
        super.layoutSubviews()
        leftIcon.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.height.equalTo(10)
            make.centerY.equalTo(textField)
        }
        let unitLabelWidth: CGFloat = 20
        let msgLabelWidth = frame.size.width - 10 - 15 - 5 - unitLabelWidth - bxtTriggerTextFieldWidth - 20
        let msgHeight = bxtTriggerTextHeight(msgLabel.text ?? "", font: msgLabel.font, width: msgLabelWidth)
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(leftIcon.snp.right).offset(5)
            make.right.equalTo(textField.snp.left).offset(-5)
            make.centerY.equalTo(textField)
            make.height.equalTo(msgHeight)
        }
        textField.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel.snp.right).offset(5)
            make.width.equalTo(bxtTriggerTextFieldWidth)
            make.centerY.equalToSuperview()
            make.height.equalTo(bxtTriggerTextFieldHeight)
        }
        unitLabel.snp.remakeConstraints { make in
            make.left.equalTo(textField.snp.right).offset(3)
            make.width.equalTo(unitLabelWidth)
            make.centerY.equalTo(textField)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    private func textFieldValueChanged(_ text: String) {
        guard !text.isEmpty else {
            delegate?.bxt_motionDetectionStopView_staticIntervalChanged("")
            return
        }
        let value = "\(Int(text) ?? 0)"
        textField.text = value
        delegate?.bxt_motionDetectionStopView_staticIntervalChanged(value)
    }

    private func updateContent() {
        guard let dataModel else { return }
        leftIcon.image = bxtImage(dataModel.selected ? "bxt_slotConfigSelectedIcon.png" : "bxt_slotConfigUnselectedIcon.png")
        isSelected = dataModel.selected
        textField.text = dataModel.staticInterval
    }
}

public final class MKBXTSlotMagneticDetectionStartViewModel: NSObject {
    public var selected: Bool = false
    public var startInterval: String = ""
    public override init() { super.init() }
}

public protocol MKBXTSlotMagneticDetectionStartViewDelegate: AnyObject {
    func bxt_magneticDetectionStartView_startIntervalChanged(_ startInterval: String)
}

public final class MKBXTSlotMagneticDetectionStartView: UIControl {
    public var dataModel: MKBXTSlotMagneticDetectionStartViewModel? {
        didSet { updateContent() }
    }
    public weak var delegate: MKBXTSlotMagneticDetectionStartViewDelegate?

    private lazy var leftIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = bxtImage("bxt_slotConfigUnselectedIcon.png")
        return imageView
    }()
    private lazy var msgLabel: UILabel = {
        let label = MKBXTSlotTriggerViewAdopter.loadMsgLabel(with: "Start advertising for")
        label.numberOfLines = 0
        return label
    }()
    private lazy var unitLabel = MKBXTSlotTriggerViewAdopter.loadMsgLabel(with: "s when magnet is absent.")
    private lazy var textField: MKSwiftTextField = {
        let textField = bxtTriggerTextField(placeholder: "0~65535")
        textField.textChangedBlock = { [weak self] text in self?.textFieldValueChanged(text) }
        return textField
    }()

    public override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(leftIcon)
        addSubview(msgLabel)
        addSubview(textField)
        addSubview(unitLabel)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    public override func layoutSubviews() {
        super.layoutSubviews()
        leftIcon.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.height.equalTo(10)
            make.centerY.equalTo(textField)
        }
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(leftIcon.snp.right).offset(5)
            make.width.equalTo(110)
            make.centerY.equalTo(textField)
            make.height.equalTo(MKFont.font(11).lineHeight)
        }
        textField.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel.snp.right).offset(2)
            make.width.equalTo(bxtTriggerTextFieldWidth)
            make.centerY.equalToSuperview()
            make.height.equalTo(bxtTriggerTextFieldHeight)
        }
        unitLabel.snp.remakeConstraints { make in
            make.left.equalTo(textField.snp.right).offset(3)
            make.right.equalTo(-15)
            make.centerY.equalTo(textField)
            make.height.equalTo(MKFont.font(11).lineHeight)
        }
    }

    private func textFieldValueChanged(_ text: String) {
        guard !text.isEmpty else {
            delegate?.bxt_magneticDetectionStartView_startIntervalChanged("")
            return
        }
        let value = "\(Int(text) ?? 0)"
        textField.text = value
        delegate?.bxt_magneticDetectionStartView_startIntervalChanged(value)
    }

    private func updateContent() {
        guard let dataModel else { return }
        leftIcon.image = bxtImage(dataModel.selected ? "bxt_slotConfigSelectedIcon.png" : "bxt_slotConfigUnselectedIcon.png")
        isSelected = dataModel.selected
        textField.text = dataModel.startInterval
    }
}

public final class MKBXTSlotMagneticDetectionStopViewModel: NSObject {
    public var selected: Bool = false
    public override init() { super.init() }
}

public final class MKBXTSlotMagneticDetectionStopView: UIControl {
    public var dataModel: MKBXTSlotMagneticDetectionStopViewModel? {
        didSet { updateContent() }
    }

    private lazy var leftIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = bxtImage("bxt_slotConfigUnselectedIcon.png")
        return imageView
    }()
    private lazy var msgLabel = MKBXTSlotTriggerViewAdopter.loadMsgLabel(with: "Stop advertising when magnet is absent.")

    public override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(leftIcon)
        addSubview(msgLabel)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    public override func layoutSubviews() {
        super.layoutSubviews()
        leftIcon.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.height.equalTo(10)
            make.centerY.equalToSuperview()
        }
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(leftIcon.snp.right).offset(5)
            make.right.equalTo(-15)
            make.centerY.equalToSuperview()
            make.height.equalTo(MKFont.font(11).lineHeight)
        }
    }

    private func updateContent() {
        guard let dataModel else { return }
        leftIcon.image = bxtImage(dataModel.selected ? "bxt_slotConfigSelectedIcon.png" : "bxt_slotConfigUnselectedIcon.png")
        isSelected = dataModel.selected
    }
}

public final class MKBXTSlotMotionDetectionViewModel: NSObject {
    public var start: Bool = false
    public var startAdvInterval: String = ""
    public var startStaticInterval: String = ""
    public var stopStaticInterval: String = ""
    public override init() { super.init() }
}

public protocol MKBXTSlotMotionDetectionViewDelegate: AnyObject {
    func bxt_motionDetectionView_startChanged(_ start: Bool)
    func bxt_motionDetectionView_startAdvIntervalChanged(_ startInterval: String)
    func bxt_motionDetectionView_startStaticIntervalChanged(_ staticInterval: String)
    func bxt_motionDetectionView_stopStaticIntervalChanged(_ staticInterval: String)
}

public final class MKBXTSlotMotionDetectionView: UIView {
    public var dataModel: MKBXTSlotMotionDetectionViewModel? {
        didSet { updateContent() }
    }
    public weak var delegate: MKBXTSlotMotionDetectionViewDelegate?

    private let noteReferenceText = "*The Beacon will start advertising for 65535s after device keep static for 65535s, and stop advertising immediately after device moves."

    private lazy var startView: MKBXTSlotMotionDetectionStartView = {
        let view = MKBXTSlotMotionDetectionStartView()
        view.delegate = self
        view.addTarget(self, action: #selector(startViewPressed), for: .touchUpInside)
        return view
    }()
    private lazy var stopView: MKBXTSlotMotionDetectionStopView = {
        let view = MKBXTSlotMotionDetectionStopView()
        view.delegate = self
        view.addTarget(self, action: #selector(stopViewPressed), for: .touchUpInside)
        return view
    }()
    private let startModel = MKBXTSlotMotionDetectionStartViewModel()
    private let stopModel = MKBXTSlotMotionDetectionStopViewModel()
    private lazy var noteLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor(red: 229 / 255.0, green: 173 / 255.0, blue: 140 / 255.0, alpha: 1)
        label.textAlignment = .left
        label.font = MKFont.font(11)
        label.numberOfLines = 0
        return label
    }()

    public override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(startView)
        addSubview(stopView)
        addSubview(noteLabel)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    public override func layoutSubviews() {
        super.layoutSubviews()
        startView.snp.remakeConstraints { make in
            make.left.right.top.equalToSuperview()
            make.height.equalTo(50)
        }
        stopView.snp.remakeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(startView.snp.bottom).offset(20)
            make.height.equalTo(50)
        }
        let height = bxtTriggerTextHeight(noteReferenceText, font: MKFont.font(11), width: frame.size.width - 30)
        noteLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(stopView.snp.bottom).offset(10)
            make.height.equalTo(height)
        }
    }

    @objc private func startViewPressed() { delegate?.bxt_motionDetectionView_startChanged(true) }
    @objc private func stopViewPressed() { delegate?.bxt_motionDetectionView_startChanged(false) }

    private func updateContent() {
        guard let dataModel else { return }
        startModel.selected = dataModel.start
        startModel.startInterval = dataModel.startAdvInterval
        startModel.staticInterval = dataModel.startStaticInterval
        startView.dataModel = startModel
        stopModel.selected = !dataModel.start
        stopModel.staticInterval = dataModel.stopStaticInterval
        stopView.dataModel = stopModel

        if !dataModel.start {
            noteLabel.text = "*The Beacon will stop advertising after device keep static for \(dataModel.stopStaticInterval)s, and start advertising immediately after device moves."
            return
        }
        if (Int(dataModel.startAdvInterval) ?? 0) == 0 {
            noteLabel.text = "*The Beacon will start advertising after device keep static for \(dataModel.startStaticInterval)s, and stop advertising immediately after device moves."
            return
        }
        noteLabel.text = "*The Beacon will start advertising for \(dataModel.startAdvInterval)s after device keep static for \(dataModel.startStaticInterval)s, and stop advertising immediately after device moves."
    }
}

extension MKBXTSlotMotionDetectionView: @MainActor MKBXTSlotMotionDetectionStartViewDelegate, @MainActor MKBXTSlotMotionDetectionStopViewDelegate {
    public func bxt_motionDetectionStartView_startIntervalChanged(_ startInterval: String) {
        delegate?.bxt_motionDetectionView_startAdvIntervalChanged(startInterval)
    }
    public func bxt_motionDetectionStartView_staticIntervalChanged(_ staticInterval: String) {
        delegate?.bxt_motionDetectionView_startStaticIntervalChanged(staticInterval)
    }
    public func bxt_motionDetectionStopView_staticIntervalChanged(_ staticInterval: String) {
        delegate?.bxt_motionDetectionView_stopStaticIntervalChanged(staticInterval)
    }
}

public final class MKBXTSlotMagneticDetectionViewModel: NSObject {
    public var start: Bool = false
    public var startAdvInterval: String = ""
    public override init() { super.init() }
}

public protocol MKBXTSlotMagneticDetectionViewDelegate: AnyObject {
    func bxt_magneticDetectionView_startChanged(_ start: Bool)
    func bxt_magneticDetectionView_startAdvIntervalChanged(_ startInterval: String)
}

public final class MKBXTSlotMagneticDetectionView: UIView {
    public var dataModel: MKBXTSlotMagneticDetectionViewModel? {
        didSet { updateContent() }
    }
    public weak var delegate: MKBXTSlotMagneticDetectionViewDelegate?

    private let noteReferenceText = "*The Beacon will start advertising for 65535s when magnet is absent, and stop advertising immediately when magnet is present."

    private lazy var startView: MKBXTSlotMagneticDetectionStartView = {
        let view = MKBXTSlotMagneticDetectionStartView()
        view.delegate = self
        view.addTarget(self, action: #selector(startViewPressed), for: .touchUpInside)
        return view
    }()
    private lazy var stopView: MKBXTSlotMagneticDetectionStopView = {
        let view = MKBXTSlotMagneticDetectionStopView()
        view.addTarget(self, action: #selector(stopViewPressed), for: .touchUpInside)
        return view
    }()
    private let startModel = MKBXTSlotMagneticDetectionStartViewModel()
    private let stopModel = MKBXTSlotMagneticDetectionStopViewModel()
    private lazy var noteLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor(red: 229 / 255.0, green: 173 / 255.0, blue: 140 / 255.0, alpha: 1)
        label.textAlignment = .left
        label.font = MKFont.font(11)
        label.numberOfLines = 0
        return label
    }()

    public override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(startView)
        addSubview(stopView)
        addSubview(noteLabel)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    public override func layoutSubviews() {
        super.layoutSubviews()
        startView.snp.remakeConstraints { make in
            make.left.right.top.equalToSuperview()
            make.height.equalTo(30)
        }
        stopView.snp.remakeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(startView.snp.bottom).offset(15)
            make.height.equalTo(30)
        }
        let height = bxtTriggerTextHeight(noteReferenceText, font: MKFont.font(11), width: frame.size.width - 30)
        noteLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(stopView.snp.bottom).offset(20)
            make.height.equalTo(height)
        }
    }

    @objc private func startViewPressed() { delegate?.bxt_magneticDetectionView_startChanged(true) }
    @objc private func stopViewPressed() { delegate?.bxt_magneticDetectionView_startChanged(false) }

    private func updateContent() {
        guard let dataModel else { return }
        startModel.selected = dataModel.start
        startModel.startInterval = dataModel.startAdvInterval
        startView.dataModel = startModel
        stopModel.selected = !dataModel.start
        stopView.dataModel = stopModel

        if !dataModel.start {
            noteLabel.text = "*The Beacon will stop advertising when magnet is absent, and start advertising immediately when magnet is present."
            return
        }
        if (Int(dataModel.startAdvInterval) ?? 0) == 0 {
            noteLabel.text = "*The Beacon will start advertising when magnet is absent, and stop advertising immediately when magnet is present."
            return
        }
        noteLabel.text = "*The Beacon will start advertising for \(dataModel.startAdvInterval)s when magnet is absent, and stop advertising immediately when magnet is present."
    }
}

extension MKBXTSlotMagneticDetectionView: @MainActor MKBXTSlotMagneticDetectionStartViewDelegate {
    public func bxt_magneticDetectionStartView_startIntervalChanged(_ startInterval: String) {
        delegate?.bxt_magneticDetectionView_startAdvIntervalChanged(startInterval)
    }
}

@MainActor
public final class MKBXTSlotTriggerViewAdopter: NSObject {
    public static func loadMsgLabel(with msg: String) -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(11)
        label.text = msg
        return label
    }
}
