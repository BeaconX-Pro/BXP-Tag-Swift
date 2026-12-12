import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public protocol MKBXTHallSensorHeaderViewDelegate: AnyObject {
    func bxt_clearMagneticTriggerCountButtonPressed()
}

public final class MKBXTHallSensorHeaderView: UIView {
    public weak var delegate: MKBXTHallSensorHeaderViewDelegate?

    private lazy var backView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.masksToBounds = true
        view.layer.cornerRadius = 8
        return view
    }()

    private lazy var statusLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Magnet status"
        return label
    }()

    private lazy var statusValueLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .right
        label.font = MKFont.font(12)
        label.text = "Present"
        return label
    }()

    private lazy var mtCountLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Magnetic trigger count"
        return label
    }()

    private lazy var mtCountValueLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .center
        label.font = MKFont.font(12)
        label.text = "0"
        return label
    }()

    private lazy var clearButton: UIButton = {
        MKSwiftUIAdaptor.createRoundedButton(title: "Clear",
                                              target: self,
                                              action: #selector(clearButtonPressed))
    }()

    public override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor(red: 242 / 255.0, green: 242 / 255.0, blue: 242 / 255.0, alpha: 1)
        addSubview(backView)
        backView.addSubview(statusLabel)
        backView.addSubview(statusValueLabel)
        backView.addSubview(mtCountLabel)
        backView.addSubview(mtCountValueLabel)
        backView.addSubview(clearButton)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        backView.snp.remakeConstraints { make in
            make.left.equalTo(5)
            make.right.equalTo(-5)
            make.top.equalTo(15)
            make.bottom.equalTo(-15)
        }
        statusLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(150)
            make.top.equalTo(5)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        statusValueLabel.snp.remakeConstraints { make in
            make.left.equalTo(statusLabel.snp.right).offset(10)
            make.right.equalTo(-15)
            make.centerY.equalTo(statusLabel)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        clearButton.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(45)
            make.top.equalTo(statusLabel.snp.bottom).offset(10)
            make.height.equalTo(30)
        }
        mtCountLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(160)
            make.centerY.equalTo(clearButton)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        mtCountValueLabel.snp.remakeConstraints { make in
            make.left.equalTo(mtCountLabel.snp.right).offset(10)
            make.right.equalTo(clearButton.snp.left).offset(-5)
            make.centerY.equalTo(clearButton)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    @objc private func clearButtonPressed() {
        delegate?.bxt_clearMagneticTriggerCountButtonPressed()
    }

    public func updateTriggerCount(_ count: String) {
        mtCountValueLabel.text = count
    }

    public func updateMagnetStatus(_ status: String) {
        statusValueLabel.text = status
    }
}
