import UIKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXTScanFilterView: UIView {
    private let offsetX: CGFloat = 10
    private let backViewHeight: CGFloat = 300
    private let signalIconWidth: CGFloat = 17
    private let signalIconHeight: CGFloat = 15
    private let noteMsg1 = "* RSSI filtering is the highest priority filtering condition. BLE Name filtering must first meet the RSSI filtering condition."

    private var searchBlock: ((String, Int) -> Void)?

    private lazy var backView: UIView = {
        let view = UIView(frame: CGRect(x: offsetX, y: -backViewHeight,
                                       width: MKScreen.width - 2 * offsetX,
                                       height: backViewHeight))
        view.backgroundColor = .white
        return view
    }()

    private lazy var nameLabel: UILabel = createLabel(text: "BLE Name")

    private lazy var nameTextField: MKSwiftTextField = {
        let textField = MKSwiftTextField(textFieldType: .normal)
        textField.maxLength = 20
        textField.textColor = MKColor.defaultText
        textField.borderStyle = .none
        textField.font = MKFont.font(13)
        textField.placeholder = "1-20 characters"
        textField.clearButtonMode = .whileEditing
        textField.layer.masksToBounds = true
        textField.layer.borderColor = MKColor.navBar.cgColor
        textField.layer.borderWidth = 0.5
        textField.layer.cornerRadius = 4
        return textField
    }()

    private lazy var minRssiLabel: UILabel = createLabel(text: "Min. RSSI")

    private lazy var rssiValueLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(14)
        label.text = "-100dBm"
        label.addSubview(lineView)
        return label
    }()

    private lazy var lineView: UIView = {
        let view = UIView()
        view.backgroundColor = MKColor.defaultText
        return view
    }()

    private lazy var signalIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = bxtImage("bxt_wifiSignalIcon.png")
        return imageView
    }()

    private lazy var graySignalIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = bxtImage("bxt_wifiGraySignalIcon.png")
        return imageView
    }()

    private lazy var slider: MKSwiftSlider = {
        let slider = MKSwiftSlider()
        slider.maximumValue = 0
        slider.minimumValue = -100
        slider.value = -100
        slider.addTarget(self, action: #selector(rssiValueChanged), for: .valueChanged)
        return slider
    }()

    private lazy var maxLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.rgb(15, 131, 255)
        label.textAlignment = .left
        label.font = MKFont.font(11)
        label.text = "0dBm"
        return label
    }()

    private lazy var minLabel: UILabel = {
        let label = UILabel()
        label.textColor = .gray
        label.textAlignment = .left
        label.font = MKFont.font(11)
        label.text = "-100dBm"
        return label
    }()

    private lazy var noteLabel1: UILabel = {
        let label = UILabel()
        label.textColor = .orange
        label.font = MKFont.font(11)
        label.numberOfLines = 0
        label.textAlignment = .left
        label.text = noteMsg1
        return label
    }()

    private lazy var doneButton: UIButton = {
        MKSwiftUIAdaptor.createRoundedButton(title: "Apply",
                                             target: self,
                                             action: #selector(doneButtonPressed))
    }()

    deinit {
        NSLog("MKBXTScanFilterView销毁")
    }

    public override init(frame: CGRect = .zero) {
        super.init(frame: frame)
        backgroundColor = UIColor(white: 0, alpha: 0.1)
        addSubview(backView)
        backView.addSubview(nameLabel)
        backView.addSubview(nameTextField)
        backView.addSubview(minRssiLabel)
        backView.addSubview(rssiValueLabel)
        backView.addSubview(signalIcon)
        backView.addSubview(graySignalIcon)
        backView.addSubview(slider)
        backView.addSubview(minLabel)
        backView.addSubview(maxLabel)
        backView.addSubview(noteLabel1)
        backView.addSubview(doneButton)
        addTapAction()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        let backViewWidth = backView.frame.width > 0 ? backView.frame.width : bounds.width - 2 * offsetX
        let textFieldPostionX = offsetX + 100 + 5
        let textFieldWidth = backViewWidth - textFieldPostionX - offsetX
        let nameLabelPostionY: CGFloat = 10
        let textSpaceY: CGFloat = 40
        let singalIconPostionY = nameLabelPostionY + textSpaceY + 25 + 30

        nameLabel.frame = CGRect(x: offsetX, y: nameLabelPostionY, width: 100, height: 30)
        nameTextField.frame = CGRect(x: textFieldPostionX, y: nameLabelPostionY, width: textFieldWidth, height: 30)
        minRssiLabel.frame = CGRect(x: offsetX, y: nameLabelPostionY + textSpaceY, width: 100, height: 25)
        rssiValueLabel.frame = CGRect(x: textFieldPostionX, y: nameLabelPostionY + textSpaceY, width: textFieldWidth, height: 25)
        lineView.frame = CGRect(x: 0, y: 24.5, width: textFieldWidth, height: 0.5)
        signalIcon.frame = CGRect(x: offsetX, y: singalIconPostionY, width: signalIconWidth, height: signalIconHeight)
        let sliderX = offsetX + signalIconWidth + 10
        slider.frame = CGRect(x: sliderX, y: singalIconPostionY, width: backViewWidth - 2 * sliderX, height: signalIconHeight)
        graySignalIcon.frame = CGRect(x: backViewWidth - offsetX - signalIconWidth, y: singalIconPostionY, width: signalIconWidth, height: signalIconHeight)
        maxLabel.frame = CGRect(x: offsetX, y: singalIconPostionY + signalIconHeight + 2, width: 50, height: MKFont.font(11).lineHeight)
        minLabel.frame = CGRect(x: backViewWidth - offsetX - 50, y: singalIconPostionY + signalIconHeight + 2, width: 50, height: MKFont.font(11).lineHeight)
        let noteSize = noteMsg1.size(withFont: MKFont.font(11),
                                     maxSize: CGSize(width: backViewWidth - 2 * offsetX,
                                                     height: .greatestFiniteMagnitude))
        noteLabel1.frame = CGRect(x: offsetX,
                                  y: singalIconPostionY + signalIconHeight + offsetX + 20,
                                  width: backViewWidth - 2 * offsetX,
                                  height: noteSize.height)
        doneButton.frame = CGRect(x: offsetX, y: backViewHeight - 40 - 45,
                                  width: backViewWidth - 2 * offsetX, height: 45)
    }

    public static func showSearchName(_ name: String?,
                                      rssi: Int,
                                      searchBlock: @escaping (String, Int) -> Void) {
        let view = MKBXTScanFilterView()
        view.showSearchName(name, rssi: rssi, searchBlock: searchBlock)
    }

    private func showSearchName(_ name: String?,
                                rssi: Int,
                                searchBlock: @escaping (String, Int) -> Void) {
        guard let window = MKApp.window else { return }
        frame = window.bounds
        backView.frame = CGRect(x: offsetX, y: -backViewHeight,
                                width: window.bounds.width - 2 * offsetX,
                                height: backViewHeight)
        window.addSubview(self)
        self.searchBlock = searchBlock
        nameTextField.text = name ?? ""
        slider.value = Float(-100 - rssi)
        rssiValueLabel.text = "\(rssi)dBm"
        UIView.animate(withDuration: 0.25) {
            self.backView.transform = CGAffineTransform(translationX: 0, y: self.backViewHeight + MKLayout.topBarHeight)
        } completion: { _ in
            self.nameTextField.becomeFirstResponder()
        }
    }

    @objc private func rssiValueChanged() {
        rssiValueLabel.text = String(format: "%.fdBm", -100 - slider.value)
    }

    @objc private func dismiss() {
        nameTextField.resignFirstResponder()
        UIView.animate(withDuration: 0.25) {
            self.backView.transform = CGAffineTransform(translationX: 0, y: -self.backViewHeight)
        } completion: { _ in
            if self.superview != nil {
                self.removeFromSuperview()
            }
        }
    }

    @objc private func doneButtonPressed() {
        nameTextField.resignFirstResponder()
        UIView.animate(withDuration: 0.25) {
            self.backView.transform = CGAffineTransform(translationX: 0, y: -self.backViewHeight)
        } completion: { _ in
            let value = String(format: "%.f", self.slider.value)
            self.searchBlock?(self.nameTextField.text ?? "", -100 - (Int(value) ?? 0))
            if self.superview != nil {
                self.removeFromSuperview()
            }
        }
    }

    private func addTapAction() {
        let singleTap = UITapGestureRecognizer(target: self, action: #selector(dismiss))
        singleTap.numberOfTouchesRequired = 1
        singleTap.numberOfTapsRequired = 1
        singleTap.delegate = self
        addGestureRecognizer(singleTap)
    }

    private func createLabel(text: String) -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(14)
        label.text = text
        return label
    }
}

extension MKBXTScanFilterView: UIGestureRecognizerDelegate {
    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        touch.view == self
    }
}
