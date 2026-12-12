import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTSlotUIDCellModel: NSObject {
    public var namespaceID: String = ""
    public var instanceID: String = ""
    public override init() { super.init() }
}

public protocol MKBXTSlotUIDCellDelegate: AnyObject {
    func bxt_advContent_namespaceIDChanged(_ text: String)
    func bxt_advContent_instanceIDChanged(_ text: String)
}

public final class MKBXTSlotUIDCell: MKSwiftBaseCell {
    public var dataModel: MKBXTSlotUIDCellModel? {
        didSet { updateContent() }
    }
    public weak var delegate: MKBXTSlotUIDCellDelegate?

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBXTSlotUIDCell {
        let identifier = "MKBXTSlotUIDCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXTSlotUIDCell {
            return cell
        }
        return MKBXTSlotUIDCell(style: .default, reuseIdentifier: identifier)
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
        imageView.image = bxtImage("bxt_slotAdvContent.png")
        return imageView
    }()

    private lazy var typeLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Adv content"
        return label
    }()

    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Namespace ID"
        return label
    }()

    private lazy var hexNameLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(12)
        label.textAlignment = .right
        label.text = "0x"
        return label
    }()

    private lazy var nameTextField: MKSwiftTextField = {
        let textField = MKSwiftTextField(textFieldType: .hexCharOnly)
        textField.placeholder = "10bytes"
        textField.maxLength = 20
        textField.textColor = MKColor.defaultText
        textField.font = MKFont.font(15)
        textField.layer.masksToBounds = true
        textField.layer.borderWidth = 0.5
        textField.layer.borderColor = MKColor.line.cgColor
        textField.layer.cornerRadius = 6
        textField.textChangedBlock = { [weak self] text in
            self?.delegate?.bxt_advContent_namespaceIDChanged(text)
        }
        return textField
    }()

    private lazy var instanceLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Instance ID"
        return label
    }()

    private lazy var hexInstanceLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(12)
        label.textAlignment = .right
        label.text = "0x"
        return label
    }()

    private lazy var instanceTextField: MKSwiftTextField = {
        let textField = MKSwiftTextField(textFieldType: .hexCharOnly)
        textField.placeholder = "6bytes"
        textField.maxLength = 12
        textField.textColor = MKColor.defaultText
        textField.font = MKFont.font(15)
        textField.layer.masksToBounds = true
        textField.layer.borderWidth = 0.5
        textField.layer.borderColor = MKColor.line.cgColor
        textField.layer.cornerRadius = 6
        textField.textChangedBlock = { [weak self] text in
            self?.delegate?.bxt_advContent_instanceIDChanged(text)
        }
        return textField
    }()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(backView)
        backView.addSubview(leftIcon)
        backView.addSubview(typeLabel)
        backView.addSubview(nameLabel)
        backView.addSubview(nameTextField)
        backView.addSubview(hexNameLabel)
        backView.addSubview(instanceLabel)
        backView.addSubview(instanceTextField)
        backView.addSubview(hexInstanceLabel)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    public override func layoutSubviews() {
        super.layoutSubviews()
        backView.snp.remakeConstraints { make in make.edges.equalToSuperview() }
        leftIcon.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.height.equalTo(22)
            make.top.equalTo(10)
        }
        typeLabel.snp.remakeConstraints { make in
            make.left.equalTo(leftIcon.snp.right).offset(15)
            make.right.equalTo(-15)
            make.centerY.equalTo(leftIcon)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        nameLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(120)
            make.centerY.equalTo(nameTextField)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        hexNameLabel.snp.remakeConstraints { make in
            make.left.equalTo(nameLabel.snp.right).offset(5)
            make.width.equalTo(30)
            make.centerY.equalTo(nameTextField)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        nameTextField.snp.remakeConstraints { make in
            make.left.equalTo(hexNameLabel.snp.right).offset(5)
            make.right.equalTo(-15)
            make.top.equalTo(leftIcon.snp.bottom).offset(10)
            make.height.equalTo(30)
        }
        instanceLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(120)
            make.centerY.equalTo(instanceTextField)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        hexInstanceLabel.snp.remakeConstraints { make in
            make.left.equalTo(instanceLabel.snp.right).offset(5)
            make.width.equalTo(30)
            make.centerY.equalTo(instanceTextField)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        instanceTextField.snp.remakeConstraints { make in
            make.left.equalTo(hexInstanceLabel.snp.right).offset(5)
            make.right.equalTo(-15)
            make.top.equalTo(nameTextField.snp.bottom).offset(10)
            make.height.equalTo(30)
        }
    }

    private func updateContent() {
        guard let dataModel else { return }
        nameTextField.text = dataModel.namespaceID
        instanceTextField.text = dataModel.instanceID
    }
}
