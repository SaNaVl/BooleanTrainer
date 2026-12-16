import UIKit

/// Единый шрифт приложения — Copperplate.
/// Используется везде: подписи, кнопки, таблицы, формулы.
enum AppFont {

    static let regularName = "Copperplate"
    static let boldName = "Copperplate-Bold"

    static func regular(_ size: CGFloat) -> UIFont {
        UIFont(name: regularName, size: size) ?? .systemFont(ofSize: size)
    }

    static func bold(_ size: CGFloat) -> UIFont {
        UIFont(name: boldName, size: size) ?? .systemFont(ofSize: size, weight: .bold)
    }

    /// Задаёт шрифт подписи и включает автоуменьшение, чтобы текст не обрезался.
    static func style(_ label: UILabel, size: CGFloat, bold: Bool = false, shrink: Bool = true) {
        label.font = bold ? self.bold(size) : regular(size)
        if shrink {
            label.adjustsFontSizeToFitWidth = true
            label.minimumScaleFactor = 0.6
        }
    }

    /// Задаёт шрифт сегментированного переключателя.
    static func style(_ control: UISegmentedControl, size: CGFloat) {
        let attributes: [NSAttributedString.Key: Any] = [.font: regular(size)]
        control.setTitleTextAttributes(attributes, for: .normal)
        control.setTitleTextAttributes(attributes, for: .selected)
    }
}

/// Кнопка, которая сама уменьшает заголовок, если он не помещается по ширине.
final class AppButton: UIButton {

    override func awakeFromNib() {
        super.awakeFromNib()
        applyStyle()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        applyStyle()
    }

    private func applyStyle() {
        titleLabel?.adjustsFontSizeToFitWidth = true
        titleLabel?.minimumScaleFactor = 0.6
        titleLabel?.lineBreakMode = .byClipping
    }
}
