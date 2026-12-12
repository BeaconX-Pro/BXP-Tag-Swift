import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTHallSensorStatusCellModel: NSObject {
    public var isOn: Bool = false

    public override init() {
        super.init()
    }
}

public protocol MKBXTHallSensorStatusCellDelegate: AnyObject {
    func bxt_hallSensorStatusChanged(_ isOn: Bool)
}

public final class MKBXTHallSensorStatusCell: MKSwiftBaseCell {
    public var dataModel: MKBXTHallSensorStatusCellModel? {
        didSet { updateContent() }
    }
    public weak var delegate: MKBXTHallSensorStatusCellDelegate?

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
        label.text = "Power off by hall sensor"
        return label
    }()

    private lazy var switchButton: UIButton = {
        let button = UIButton(type: .custom)
        button.addTarget(self, action: #selector(switchButtonPressed), for: .touchUpInside)
        return button
    }()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = UIColor(red: 242 / 255.0, green: 242 / 255.0, blue: 242 / 255.0, alpha: 1)
        contentView.addSubview(backView)
        backView.addSubview(msgLabel)
        backView.addSubview(switchButton)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public static func initCellWithTableView(_ tableView: UITableView) -> MKBXTHallSensorStatusCell {
        let identifier = "MKBXTHallSensorStatusCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXTHallSensorStatusCell {
            return cell
        }
        return MKBXTHallSensorStatusCell(style: .default, reuseIdentifier: identifier)
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        backView.snp.remakeConstraints { make in
            make.left.equalTo(5)
            make.right.equalTo(-5)
            make.top.equalTo(5)
            make.bottom.equalTo(-5)
        }
        switchButton.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(40)
            make.centerY.equalTo(backView)
            make.height.equalTo(30)
        }
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(switchButton.snp.left).offset(-15)
            make.centerY.equalTo(backView)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
    }

    @objc private func switchButtonPressed() {
        switchButton.isSelected.toggle()
        updateSwitchIcon()
        delegate?.bxt_hallSensorStatusChanged(switchButton.isSelected)
    }

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        switchButton.isSelected = dataModel.isOn
        updateSwitchIcon()
    }

    private func updateSwitchIcon() {
        let iconName = switchButton.isSelected ? "bxt_switchSelectedIcon.png" : "bxt_switchUnselectedIcon.png"
        switchButton.setImage(bxtImage(iconName), for: .normal)
    }
}
