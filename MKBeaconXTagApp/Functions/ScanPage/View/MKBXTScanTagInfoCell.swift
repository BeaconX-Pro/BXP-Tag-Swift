import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI
import MKSwiftBeaconXCustomUI

public final class MKBXTScanTagInfoCellModel: MKSwiftBXScanBaseModel {
    public var magneticStatus: Bool = false
    public var magneticCount: String = ""
    public var triaxialSensor: Bool = false
    public var motionStatus: Bool = false
    public var motionCount: String = ""
    public var xData: String = ""
    public var yData: String = ""
    public var zData: String = ""

    public override init() {
        super.init()
    }
}

public final class MKBXTScanTagInfoCell: MKSwiftBaseCell {
    public var dataModel: MKBXTScanTagInfoCellModel? {
        didSet { updateContent() }
    }

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBXTScanTagInfoCell {
        let identifier = "MKBXTScanTagInfoCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXTScanTagInfoCell {
            return cell
        }
        return MKBXTScanTagInfoCell(style: .default, reuseIdentifier: identifier)
    }

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(15)
        label.text = "Tag info"
        return label
    }()

    private lazy var msLabel: UILabel = {
        let label = createLabel()
        label.text = "Magnetic status"
        return label
    }()
    private lazy var msValueLabel = createLabel()

    private lazy var mtcLabel: UILabel = {
        let label = createLabel()
        label.text = "Magnetic trigger count"
        return label
    }()
    private lazy var mtcValueLabel = createLabel()

    private lazy var mosLabel: UILabel = {
        let label = createLabel()
        label.text = "Motion status"
        return label
    }()
    private lazy var mosValueLabel = createLabel()

    private lazy var motcLabel: UILabel = {
        let label = createLabel()
        label.text = "Motion trigger count"
        return label
    }()
    private lazy var motcValueLabel = createLabel()

    private lazy var accLabel: UILabel = {
        let label = createLabel()
        label.text = "Acceleration"
        return label
    }()
    private lazy var accValueLabel = createLabel()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(msLabel)
        contentView.addSubview(msValueLabel)
        contentView.addSubview(mtcLabel)
        contentView.addSubview(mtcValueLabel)
        contentView.addSubview(mosLabel)
        contentView.addSubview(mosValueLabel)
        contentView.addSubview(motcLabel)
        contentView.addSubview(motcValueLabel)
        contentView.addSubview(accLabel)
        contentView.addSubview(accValueLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(22)
            make.right.equalTo(-10)
            make.top.equalTo(10)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        msLabel.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel)
            make.right.equalTo(contentView.snp.centerX).offset(-2)
            make.top.equalTo(msgLabel.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        msValueLabel.snp.remakeConstraints { make in
            make.left.equalTo(contentView.snp.centerX)
            make.right.equalTo(-15)
            make.centerY.equalTo(msLabel)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        mtcLabel.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel)
            make.right.equalTo(contentView.snp.centerX).offset(-2)
            make.top.equalTo(msLabel.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        mtcValueLabel.snp.remakeConstraints { make in
            make.left.equalTo(contentView.snp.centerX)
            make.right.equalTo(-15)
            make.centerY.equalTo(mtcLabel)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        mosLabel.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel)
            make.right.equalTo(contentView.snp.centerX).offset(-2)
            make.top.equalTo(mtcLabel.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        mosValueLabel.snp.remakeConstraints { make in
            make.left.equalTo(contentView.snp.centerX)
            make.right.equalTo(-15)
            make.centerY.equalTo(mosLabel)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        motcLabel.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel)
            make.right.equalTo(contentView.snp.centerX).offset(-2)
            make.top.equalTo(mosLabel.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        motcValueLabel.snp.remakeConstraints { make in
            make.left.equalTo(contentView.snp.centerX)
            make.right.equalTo(-15)
            make.centerY.equalTo(motcLabel)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        accLabel.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel)
            make.right.equalTo(contentView.snp.centerX).offset(-2)
            make.top.equalTo(motcLabel.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        accValueLabel.snp.remakeConstraints { make in
            make.left.equalTo(contentView.snp.centerX)
            make.right.equalTo(-15)
            make.centerY.equalTo(accLabel)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    private func updateContent() {
        guard let model = dataModel else { return }
        msValueLabel.text = model.magneticStatus ? "Absent" : "Present"
        mtcValueLabel.text = model.magneticCount
        mosLabel.isHidden = !model.triaxialSensor
        mosValueLabel.isHidden = !model.triaxialSensor
        motcLabel.isHidden = !model.triaxialSensor
        motcValueLabel.isHidden = !model.triaxialSensor
        accLabel.isHidden = !model.triaxialSensor
        accValueLabel.isHidden = !model.triaxialSensor
        if model.triaxialSensor {
            mosValueLabel.text = model.motionStatus ? "In progress" : "No Movement"
            motcValueLabel.text = model.motionCount
            accValueLabel.text = "X: \(model.xData)mg;Y: \(model.yData)mg;Z: \(model.zData)mg"
        }
    }

    private func createLabel() -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.rgb(184, 184, 184)
        label.textAlignment = .left
        label.font = MKFont.font(10)
        return label
    }
}
