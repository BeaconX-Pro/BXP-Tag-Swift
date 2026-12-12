import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTSlotTagInfoCellModel: NSObject {
    public var deviceName: String = ""
    public var tagID: String = ""
    public override init() { super.init() }
}

public protocol MKBXTSlotTagInfoCellDelegate: AnyObject {
    func bxt_advContent_tagInfo_deviceNameChanged(_ text: String)
    func bxt_advContent_tagInfo_tagIDChanged(_ text: String)
}

public final class MKBXTSlotTagInfoCell: MKSwiftBaseCell {
    public var dataModel: MKBXTSlotTagInfoCellModel? {
        didSet { updateContent() }
    }
    public weak var delegate: MKBXTSlotTagInfoCellDelegate?

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBXTSlotTagInfoCell {
        let identifier = "MKBXTSlotTagInfoCellIdenth"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXTSlotTagInfoCell {
            return cell
        }
        return MKBXTSlotTagInfoCell(style: .default, reuseIdentifier: identifier)
    }

    private let offsetX: CGFloat = 10
    private let iconWidth: CGFloat = 22
    private let iconHeight: CGFloat = 22

    private lazy var backView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.masksToBounds = true
        view.layer.cornerRadius = 8
        return view
    }()

    private lazy var icon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = bxtImage("bxt_slotAdvContent.png")
        return imageView
    }()

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Adv content"
        return label
    }()

    private lazy var deviceNameLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(13)
        label.text = "Device name"
        return label
    }()

    private lazy var nameTextField: MKSwiftTextField = {
        let textField = MKSwiftTextField(textFieldType: .normal)
        textField.placeholder = "1 - 20 characters."
        textField.maxLength = 20
        textField.textColor = MKColor.defaultText
        textField.font = MKFont.font(15)
        textField.layer.masksToBounds = true
        textField.layer.borderWidth = 0.5
        textField.layer.borderColor = MKColor.line.cgColor
        textField.layer.cornerRadius = 6
        textField.textChangedBlock = { [weak self] text in
            self?.delegate?.bxt_advContent_tagInfo_deviceNameChanged(text)
        }
        return textField
    }()

    private lazy var tagIDLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(13)
        label.text = "Tag ID"
        return label
    }()

    private lazy var xLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .right
        label.font = MKFont.font(11)
        label.text = "0x"
        return label
    }()

    private lazy var tagIDTextField: MKSwiftTextField = {
        let textField = MKSwiftTextField(textFieldType: .hexCharOnly)
        textField.placeholder = "1-6 bytes"
        textField.maxLength = 12
        textField.textColor = MKColor.defaultText
        textField.font = MKFont.font(15)
        textField.layer.masksToBounds = true
        textField.layer.borderWidth = 0.5
        textField.layer.borderColor = MKColor.line.cgColor
        textField.layer.cornerRadius = 6
        textField.textChangedBlock = { [weak self] text in
            self?.delegate?.bxt_advContent_tagInfo_tagIDChanged(text)
        }
        return textField
    }()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(backView)
        backView.addSubview(icon)
        backView.addSubview(msgLabel)
        backView.addSubview(deviceNameLabel)
        backView.addSubview(nameTextField)
        backView.addSubview(tagIDLabel)
        backView.addSubview(xLabel)
        backView.addSubview(tagIDTextField)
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
        icon.snp.remakeConstraints { make in
            make.left.equalTo(offsetX)
            make.width.equalTo(iconWidth)
            make.top.equalTo(5)
            make.height.equalTo(iconHeight)
        }
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(icon.snp.right).offset(10)
            make.right.equalTo(-offsetX)
            make.centerY.equalTo(icon)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        deviceNameLabel.snp.remakeConstraints { make in
            make.left.equalTo(offsetX)
            make.width.equalTo(110)
            make.centerY.equalTo(nameTextField)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        nameTextField.snp.remakeConstraints { make in
            make.left.equalTo(deviceNameLabel.snp.right).offset(30)
            make.right.equalTo(-offsetX)
            make.top.equalTo(icon.snp.bottom).offset(10)
            make.height.equalTo(25)
        }
        tagIDLabel.snp.remakeConstraints { make in
            make.left.equalTo(offsetX)
            make.width.equalTo(110)
            make.centerY.equalTo(tagIDTextField)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        xLabel.snp.remakeConstraints { make in
            make.left.equalTo(tagIDLabel.snp.right).offset(10)
            make.width.equalTo(15)
            make.centerY.equalTo(tagIDTextField)
            make.height.equalTo(MKFont.font(11).lineHeight)
        }
        tagIDTextField.snp.remakeConstraints { make in
            make.left.equalTo(xLabel.snp.right).offset(5)
            make.right.equalTo(-offsetX)
            make.top.equalTo(nameTextField.snp.bottom).offset(10)
            make.height.equalTo(25)
        }
    }

    private func updateContent() {
        guard let dataModel else { return }
        nameTextField.text = dataModel.deviceName
        tagIDTextField.text = dataModel.tagID
    }
}
