import UIKit

class ResultViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var exitButton: UIButton!
    @IBOutlet weak var scoreLabel: UILabel!
    @IBOutlet weak var tableView: UITableView!
    
    // MARK: - Properties
    var score = 0
    var totalQuestions = 0
    var userAnswers: [UserAnswer] = []
    var testMode: String = "trainer"
    var testDifficulty: String = "medium"
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light
        setupUI()
        exitButton.layer.cornerRadius = 10
        saveResultToBackendIfNeeded()
    }
    
    private func saveResultToBackendIfNeeded() {
        guard NetworkService.shared.isLoggedIn else { return }
        
        NetworkService.shared.sendResult(
            mode: testMode,
            difficulty: testDifficulty,
            score: score,
            totalQuestions: totalQuestions
        ) { [weak self] result in
            guard let self = self else { return }
            if case .success = result {
                self.scoreLabel.text = "Результат: \(self.score) из \(self.totalQuestions) • Сохранено ✓"
            }
        }
    }
    
    private func setupUI() {
        scoreLabel.adjustsFontSizeToFitWidth = true
        scoreLabel.minimumScaleFactor = 0.5
        scoreLabel.text = "Результат: \(score) из \(totalQuestions)"
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "ResultCell")
        tableView.backgroundColor = .white
        tableView.separatorStyle = .singleLine
    }
    
    @IBAction func exitButtonTapped(_ sender: UIButton) {
        // Возвращаемся на главный экран
        view.window?.rootViewController?.dismiss(animated: true)
    }
}

// MARK: - UITableViewDelegate, UITableViewDataSource
extension ResultViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return userAnswers.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ResultCell", for: indexPath)
        let answer = userAnswers[indexPath.row]
        
        cell.textLabel?.text = "Вопрос \(indexPath.row + 1): \(answer.questionText)"
        cell.textLabel?.font = AppFont.regular(14)
        cell.textLabel?.textColor = .black
        cell.textLabel?.numberOfLines = 0
        
        if answer.isCorrect {
            cell.backgroundColor = UIColor.green.withAlphaComponent(0.2)
        } else {
            cell.backgroundColor = UIColor.red.withAlphaComponent(0.2)
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let answer = userAnswers[indexPath.row]
        
        var message = """
        Ваш ответ: \(answer.userAnswerText)
        Правильный ответ: \(answer.correctAnswerText)
        """
        
        if let explanation = answer.explanation, !explanation.isEmpty {
            message += "\n\n📖 Разбор решения:\n\(explanation)"
        }
        
        let title = answer.isCorrect ? "✅ Правильно" : "❌ Ошибка в задании"
        
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Понятно", style: .default))
        present(alert, animated: true)
    }
}
