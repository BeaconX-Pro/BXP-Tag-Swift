import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTSlotURLCellModel: NSObject {
    public var urlType: Int = 0
    public var urlContent: String = ""
    public override init() { super.init() }
}

public protocol MKBXTSlotURLCellDelegate: AnyObject {
    func bxt_advContent_urlTypeChanged(_ urlType: Int)
    func bxt_advContent_urlContentChanged(_ content: String)
}

public final class MKBXTSlotURLCell: MKSwiftBaseCell {
    public var dataModel: MKBXTSlotURLCellModel? {
        didSet { updateContent() }
    }
    public weak var delegate: MKBXTSlotURLCellDelegate?

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBXTSlotURLCell {
        let identifier = "MKBXTSlotURLCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXTSlotURLCell {
            return cell
        }
        return MKBXTSlotURLCell(style: .default, reuseIdentifier: identifier)
    }

    private let urlTypeList = ["http://www.", "https://www.", "http://", "https://"]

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

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(14)
        label.textAlignment = .left
        label.text = "URL"
        return label
    }()

    private lazy var urlTypeLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.textColor = UIColor(red: 111 / 255.0, green: 111 / 255.0, blue: 111 / 255.0, alpha: 1)
        label.font = MKFont.font(12)
        label.text = "http://www."
        label.layer.masksToBounds = true
        label.layer.borderWidth = 0.5
        label.layer.borderColor = MKColor.line.cgColor
        label.layer.cornerRadius = 2
        label.isUserInteractionEnabled = true
        label.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(urlTypeLabelPressed)))
        return label
    }()

    private lazy var textField: MKSwiftTextField = {
        let textField = MKSwiftTextField(textFieldType: .normal)
        textField.placeholder = "mokoblue.com/"
        textField.maxLength = 17
        textField.textColor = MKColor.defaultText
        textField.font = MKFont.font(15)
        textField.layer.masksToBounds = true
        textField.layer.borderWidth = 0.5
        textField.layer.borderColor = MKColor.line.cgColor
        textField.layer.cornerRadius = 6
        textField.textChangedBlock = { [weak self] text in
            self?.delegate?.bxt_advContent_urlContentChanged(text)
        }
        return textField
    }()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(backView)
        backView.addSubview(leftIcon)
        backView.addSubview(typeLabel)
        backView.addSubview(msgLabel)
        backView.addSubview(urlTypeLabel)
        backView.addSubview(textField)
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
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(40)
            make.centerY.equalTo(textField)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        urlTypeLabel.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel.snp.right).offset(15)
            make.width.equalTo(80)
            make.centerY.equalTo(textField)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        textField.snp.remakeConstraints { make in
            make.left.equalTo(urlTypeLabel.snp.right).offset(5)
            make.right.equalTo(-15)
            make.top.equalTo(leftIcon.snp.bottom).offset(15)
            make.height.equalTo(30)
        }
    }

    @objc private func urlTypeLabelPressed() {
        let index = urlTypeList.firstIndex(of: urlTypeLabel.text ?? "") ?? 0
        let picker = MKSwiftPickerView()
        picker.showPickView(with: urlTypeList, selectedRow: index) { [weak self] row in
            guard let self else { return }
            self.urlTypeLabel.text = self.urlTypeList[row]
            self.delegate?.bxt_advContent_urlTypeChanged(row)
        }
    }

    private func updateContent() {
        guard let dataModel else { return }
        urlTypeLabel.text = urlTypeList[dataModel.urlType]
        textField.text = dataModel.urlContent
    }
}
