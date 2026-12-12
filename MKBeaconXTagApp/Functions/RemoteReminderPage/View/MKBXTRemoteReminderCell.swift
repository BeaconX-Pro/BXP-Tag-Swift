import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTRemoteReminderCellModel: NSObject {
    public var msg: String = ""
    public var index: Int = 0

    public override init() {
        super.init()
    }
}

public protocol MKBXTRemoteReminderCellDelegate: AnyObject {
    func bxt_remindButtonPressed(_ index: Int)
}

public final class MKBXTRemoteReminderCell: MKSwiftBaseCell {
    public var dataModel: MKBXTRemoteReminderCellModel? {
        didSet { updateContent() }
    }
    public weak var delegate: MKBXTRemoteReminderCellDelegate?

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(15)
        return label
    }()

    private lazy var remindButton: UIButton = {
        MKSwiftUIAdaptor.createRoundedButton(title: "Remind",
                                              target: self,
                                              action: #selector(remindButtonPressed))
    }()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(remindButton)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public static func initCellWithTableView(_ tableView: UITableView) -> MKBXTRemoteReminderCell {
        let identifier = "MKBXTRemoteReminderCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXTRemoteReminderCell {
            return cell
        }
        return MKBXTRemoteReminderCell(style: .default, reuseIdentifier: identifier)
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        remindButton.snp.makeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(60)
            make.centerY.equalTo(contentView)
            make.height.equalTo(35)
        }
        msgLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(remindButton.snp.left).offset(-15)
            make.centerY.equalTo(contentView)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
    }

    @objc private func remindButtonPressed() {
        delegate?.bxt_remindButtonPressed(dataModel?.index ?? 0)
    }

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        msgLabel.text = dataModel.msg
    }
}
