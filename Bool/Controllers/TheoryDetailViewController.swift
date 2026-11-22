import UIKit

/// Контроллер детального просмотра темы теории
class TheoryDetailViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var contentTextView: UITextView!
    
    // MARK: - Свойства
    var topic: TheoryTopic?
    
    // MARK: - Жизненный цикл
    
    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light
        view.backgroundColor = .white
        
        backButton?.layer.cornerRadius = 10
        setupContent()
    }
    
    private func setupContent() {
        guard let topic = topic else { return }
        
        titleLabel?.text = topic.title
        titleLabel?.adjustsFontSizeToFitWidth = true
        titleLabel?.minimumScaleFactor = 0.6
        
        let attributed = NSMutableAttributedString()
        
        for (index, section) in topic.sections.enumerated() {
            // Заголовок подраздела
            let headingAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont(name: "Copperplate", size: 19) ?? UIFont.systemFont(ofSize: 19, weight: .bold),
                .foregroundColor: UIColor.black
            ]
            attributed.append(NSAttributedString(string: "\(section.heading)\n", attributes: headingAttrs))
            
            // Текст подраздела
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.lineSpacing = 4
            paragraphStyle.paragraphSpacing = 10
            
            let bodyAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 15, weight: .regular),
                .foregroundColor: UIColor.darkGray,
                .paragraphStyle: paragraphStyle
            ]
            attributed.append(NSAttributedString(string: "\(section.body)\n", attributes: bodyAttrs))
            
            // Формула (если есть)
            if let formula = section.formula {
                let formulaStyle = NSMutableParagraphStyle()
                formulaStyle.paragraphSpacing = 8
                
                let formulaAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.monospacedSystemFont(ofSize: 15, weight: .bold),
                    .foregroundColor: UIColor(named: "AccentColor") ?? .systemBlue,
                    .paragraphStyle: formulaStyle
                ]
                attributed.append(NSAttributedString(string: "📐 Формула:\n   \(formula)\n", attributes: formulaAttrs))
            }
            
            // Пример (если есть)
            if let example = section.example {
                let exampleStyle = NSMutableParagraphStyle()
                exampleStyle.paragraphSpacing = 12
                
                let exampleAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.italicSystemFont(ofSize: 14),
                    .foregroundColor: UIColor.systemIndigo,
                    .paragraphStyle: exampleStyle
                ]
                attributed.append(NSAttributedString(string: "💡 Пример:\n   \(example)\n", attributes: exampleAttrs))
            }
            
            // Разделитель между секциями
            if index < topic.sections.count - 1 {
                attributed.append(NSAttributedString(string: "\n───────────────\n\n", attributes: [
                    .foregroundColor: UIColor.systemGray4,
                    .font: UIFont.systemFont(ofSize: 12)
                ]))
            }
        }
        
        contentTextView?.attributedText = attributed
        contentTextView?.isEditable = false
        contentTextView?.backgroundColor = .clear
    }
    
    // MARK: - IBActions
    
    @IBAction func backButtonTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }
}
