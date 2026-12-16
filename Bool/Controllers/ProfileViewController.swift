import UIKit

/// Личный кабинет авторизованного пользователя: статистика и история решений.
public class ProfileViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!

    @IBOutlet weak var profileContainerView: UIView!
    @IBOutlet weak var userCardView: UIView!
    @IBOutlet weak var usernameLabel: UILabel!
    @IBOutlet weak var statsSummaryLabel: UILabel!
    @IBOutlet weak var logoutButton: UIButton!
    @IBOutlet weak var historyTitleLabel: UILabel!
    @IBOutlet weak var historyTableView: UITableView!

    // MARK: - Свойства

    private var recentResults: [TestResultItem] = []
    private let refreshControl = UIRefreshControl()

    private let statsTextColor = UIColor(white: 0.33333333333333331, alpha: 1)

    // MARK: - Lifecycle

    public override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light

        styleViews()
        setupActions()
        setupTableView()

        usernameLabel.text = "Студент: \(NetworkService.shared.currentUsername ?? "Пользователь")"
    }

    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if NetworkService.shared.isLoggedIn {
            usernameLabel.text = "Студент: \(NetworkService.shared.currentUsername ?? "Пользователь")"
            loadStats()
        }
    }

    // MARK: - Настройка

    private func styleViews() {
        userCardView.layer.cornerRadius = 12
    }

    private func setupTableView() {
        historyTableView.delegate = self
        historyTableView.dataSource = self
        historyTableView.register(UITableViewCell.self, forCellReuseIdentifier: "HistoryCell")
        refreshControl.addTarget(self, action: #selector(loadStats), for: .valueChanged)
        historyTableView.refreshControl = refreshControl
    }

    private func setupActions() {
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        logoutButton.addTarget(self, action: #selector(logoutTapped), for: .touchUpInside)
    }

    // MARK: - Actions

    @objc private func backTapped() {
        dismiss(animated: true, completion: nil)
    }

    @objc private func logoutTapped() {
        let alert = UIAlertController(title: "Выход", message: "Вы уверены, что хотите выйти из профиля?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: "Выйти", style: .destructive) { [weak self] _ in
            NetworkService.shared.logout()
            self?.recentResults.removeAll()
            self?.historyTableView.reloadData()
            self?.showAuthScreen()
        })
        present(alert, animated: true)
    }

    /// После выхода заменяет личный кабинет на экран входа.
    private func showAuthScreen() {
        let storyboard = self.storyboard ?? UIStoryboard(name: "Main", bundle: nil)
        let authVC = storyboard.instantiateViewController(withIdentifier: "AuthViewController")
        authVC.modalPresentationStyle = .fullScreen

        guard let presenter = presentingViewController else {
            present(authVC, animated: true)
            return
        }

        dismiss(animated: false) {
            presenter.present(authVC, animated: true)
        }
    }

    @objc private func loadStats() {
        activityIndicator.startAnimating()
        NetworkService.shared.fetchStats { [weak self] result in
            guard let self = self else { return }
            self.activityIndicator.stopAnimating()
            self.refreshControl.endRefreshing()

            switch result {
            case .success(let stats):
                let accuracyPct = Int(stats.overall_accuracy * 100)
                self.statsSummaryLabel.textColor = self.statsTextColor
                self.statsSummaryLabel.text = """
                📊 Всего тестов решено: \(stats.total_tests)
                🎯 Точность: \(accuracyPct)% (\(stats.total_score) из \(stats.total_questions) верно)
                📌 Тренажер: \(stats.trainer_tests) | Таблицы: \(stats.truth_table_tests) | Формулы: \(stats.custom_formula_tests)
                """
                self.recentResults = stats.recent_results
                self.historyTableView.reloadData()
            case .failure(let error):
                self.statsSummaryLabel.textColor = .systemRed
                self.statsSummaryLabel.text = "Не удалось загрузить статистику: \(error.localizedDescription)"
            }
        }
    }
}

// MARK: - UITableViewDataSource, UITableViewDelegate

extension ProfileViewController: UITableViewDataSource, UITableViewDelegate {

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if recentResults.isEmpty {
            return 1
        }
        return recentResults.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "HistoryCell", for: indexPath)

        if recentResults.isEmpty {
            cell.textLabel?.text = "Пока нет сохраненных результатов тестов"
            cell.textLabel?.numberOfLines = 1
            cell.textLabel?.font = AppFont.regular(14)
            cell.textLabel?.textColor = .gray
            cell.detailTextLabel?.text = nil
            cell.selectionStyle = .none
            return cell
        }

        let item = recentResults[indexPath.row]
        let pct = Int(item.accuracy * 100)

        // Форматируем дату
        var dateStr = item.completed_at
        if dateStr.count >= 16 {
            // ISO 8601 обрезка до YYYY-MM-DD HH:mm
            let prefix = dateStr.prefix(16).replacingOccurrences(of: "T", with: " ")
            dateStr = String(prefix)
        }

        cell.textLabel?.numberOfLines = 2
        cell.textLabel?.text = "\(item.modeDisplayName) (\(item.difficultyDisplayName))\nРезультат: \(item.score)/\(item.total_questions) (\(pct)%) • \(dateStr)"
        cell.textLabel?.font = AppFont.regular(13)
        cell.textLabel?.textColor = .label
        cell.selectionStyle = .none
        cell.imageView?.isHidden = false

        if item.accuracy >= 0.75 {
            cell.imageView?.image = UIImage(systemName: "checkmark.circle.fill")
            cell.imageView?.tintColor = .systemGreen
        } else {
            cell.imageView?.image = UIImage(systemName: "exclamationmark.circle.fill")
            cell.imageView?.tintColor = .systemOrange
        }

        return cell
    }
}
