import UIKit

public class ProfileViewController: UIViewController {

    // MARK: - UI Elements (Programmatic & Storyboard Compatible)
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Личный кабинет"
        label.font = UIFont(name: "Copperplate-Bold", size: 22) ?? UIFont.boldSystemFont(ofSize: 22)
        label.textAlignment = .center
        label.textColor = UIColor(named: "AccentColor") ?? .systemBlue
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let backButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Назад", for: .normal)
        button.titleLabel?.font = UIFont(name: "Copperplate", size: 16) ?? UIFont.systemFont(ofSize: 16, weight: .semibold)
        button.tintColor = UIColor(named: "AccentColor") ?? .systemBlue
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    // Auth Container
    private let authContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.systemGray6
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let authSegmentedControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["Вход", "Регистрация"])
        sc.selectedSegmentIndex = 0
        sc.translatesAutoresizingMaskIntoConstraints = false
        return sc
    }()
    
    private let usernameTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Имя студента / логин"
        tf.borderStyle = .roundedRect
        tf.autocapitalizationType = .none
        tf.autocorrectionType = .no
        tf.font = UIFont.systemFont(ofSize: 15)
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let passwordTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Пароль"
        tf.borderStyle = .roundedRect
        tf.isSecureTextEntry = true
        tf.font = UIFont.systemFont(ofSize: 15)
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let authActionButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Войти", for: .normal)
        btn.titleLabel?.font = UIFont(name: "Copperplate-Bold", size: 17) ?? UIFont.boldSystemFont(ofSize: 17)
        btn.backgroundColor = UIColor(named: "AccentColor") ?? .systemBlue
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 10
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    // Profile & Stats Container
    private let profileContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let userCardView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.systemGray6
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let usernameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "Copperplate-Bold", size: 18) ?? UIFont.boldSystemFont(ofSize: 18)
        label.textColor = .black
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let statsSummaryLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .darkGray
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let logoutButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Выйти из аккаунта", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        btn.setTitleColor(.systemRed, for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let historyTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "История последних решений"
        label.font = UIFont(name: "Copperplate-Bold", size: 16) ?? UIFont.boldSystemFont(ofSize: 16)
        label.textColor = UIColor(named: "AccentColor") ?? .systemBlue
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let historyTableView: UITableView = {
        let tv = UITableView()
        tv.backgroundColor = .clear
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    // Server Configuration Bar
    private let serverCardView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.systemGray6
        view.layer.cornerRadius = 10
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let serverUrlField: UITextField = {
        let tf = UITextField()
        tf.font = UIFont.systemFont(ofSize: 12)
        tf.borderStyle = .roundedRect
        tf.autocapitalizationType = .none
        tf.autocorrectionType = .no
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let serverCheckButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Связь", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let serverStatusLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 11)
        label.textColor = .gray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let ai = UIActivityIndicatorView(style: .medium)
        ai.hidesWhenStopped = true
        ai.translatesAutoresizingMaskIntoConstraints = false
        return ai
    }()
    
    private var recentResults: [TestResultItem] = []
    private let refreshControl = UIRefreshControl()

    // MARK: - Lifecycle
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        overrideUserInterfaceStyle = .light
        
        setupViews()
        setupActions()
        setupTableView()
        
        serverUrlField.text = NetworkService.shared.baseURL
        checkServerStatus()
        updateAuthState()
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if NetworkService.shared.isLoggedIn {
            loadStats()
        }
    }
    
    // MARK: - Setup UI
    
    private func setupViews() {
        view.addSubview(backButton)
        view.addSubview(titleLabel)
        view.addSubview(activityIndicator)
        
        // Server Bar at the bottom
        view.addSubview(serverCardView)
        serverCardView.addSubview(serverUrlField)
        serverCardView.addSubview(serverCheckButton)
        serverCardView.addSubview(serverStatusLabel)
        
        // Containers
        view.addSubview(authContainerView)
        authContainerView.addSubview(authSegmentedControl)
        authContainerView.addSubview(usernameTextField)
        authContainerView.addSubview(passwordTextField)
        authContainerView.addSubview(authActionButton)
        
        view.addSubview(profileContainerView)
        profileContainerView.addSubview(userCardView)
        userCardView.addSubview(usernameLabel)
        userCardView.addSubview(statsSummaryLabel)
        userCardView.addSubview(logoutButton)
        
        profileContainerView.addSubview(historyTitleLabel)
        profileContainerView.addSubview(historyTableView)
        
        NSLayoutConstraint.activate([
            // Top Bar
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            
            titleLabel.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            activityIndicator.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),
            activityIndicator.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            // Server Bar (Bottom)
            serverCardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            serverCardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            serverCardView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8),
            
            serverUrlField.topAnchor.constraint(equalTo: serverCardView.topAnchor, constant: 8),
            serverUrlField.leadingAnchor.constraint(equalTo: serverCardView.leadingAnchor, constant: 8),
            serverUrlField.trailingAnchor.constraint(equalTo: serverCheckButton.leadingAnchor, constant: -8),
            serverUrlField.heightAnchor.constraint(equalToConstant: 28),
            
            serverCheckButton.centerYAnchor.constraint(equalTo: serverUrlField.centerYAnchor),
            serverCheckButton.trailingAnchor.constraint(equalTo: serverCardView.trailingAnchor, constant: -8),
            serverCheckButton.widthAnchor.constraint(equalToConstant: 60),
            
            serverStatusLabel.topAnchor.constraint(equalTo: serverUrlField.bottomAnchor, constant: 4),
            serverStatusLabel.leadingAnchor.constraint(equalTo: serverCardView.leadingAnchor, constant: 8),
            serverStatusLabel.trailingAnchor.constraint(equalTo: serverCardView.trailingAnchor, constant: -8),
            serverStatusLabel.bottomAnchor.constraint(equalTo: serverCardView.bottomAnchor, constant: -8),
            
            // Auth Container
            authContainerView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 30),
            authContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            authContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            authSegmentedControl.topAnchor.constraint(equalTo: authContainerView.topAnchor, constant: 16),
            authSegmentedControl.leadingAnchor.constraint(equalTo: authContainerView.leadingAnchor, constant: 16),
            authSegmentedControl.trailingAnchor.constraint(equalTo: authContainerView.trailingAnchor, constant: -16),
            
            usernameTextField.topAnchor.constraint(equalTo: authSegmentedControl.bottomAnchor, constant: 16),
            usernameTextField.leadingAnchor.constraint(equalTo: authContainerView.leadingAnchor, constant: 16),
            usernameTextField.trailingAnchor.constraint(equalTo: authContainerView.trailingAnchor, constant: -16),
            usernameTextField.heightAnchor.constraint(equalToConstant: 40),
            
            passwordTextField.topAnchor.constraint(equalTo: usernameTextField.bottomAnchor, constant: 12),
            passwordTextField.leadingAnchor.constraint(equalTo: authContainerView.leadingAnchor, constant: 16),
            passwordTextField.trailingAnchor.constraint(equalTo: authContainerView.trailingAnchor, constant: -16),
            passwordTextField.heightAnchor.constraint(equalToConstant: 40),
            
            authActionButton.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 16),
            authActionButton.leadingAnchor.constraint(equalTo: authContainerView.leadingAnchor, constant: 16),
            authActionButton.trailingAnchor.constraint(equalTo: authContainerView.trailingAnchor, constant: -16),
            authActionButton.heightAnchor.constraint(equalToConstant: 44),
            authActionButton.bottomAnchor.constraint(equalTo: authContainerView.bottomAnchor, constant: -16),
            
            // Profile Container
            profileContainerView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 16),
            profileContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            profileContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            profileContainerView.bottomAnchor.constraint(equalTo: serverCardView.topAnchor, constant: -12),
            
            userCardView.topAnchor.constraint(equalTo: profileContainerView.topAnchor),
            userCardView.leadingAnchor.constraint(equalTo: profileContainerView.leadingAnchor),
            userCardView.trailingAnchor.constraint(equalTo: profileContainerView.trailingAnchor),
            
            usernameLabel.topAnchor.constraint(equalTo: userCardView.topAnchor, constant: 12),
            usernameLabel.leadingAnchor.constraint(equalTo: userCardView.leadingAnchor, constant: 12),
            usernameLabel.trailingAnchor.constraint(equalTo: logoutButton.leadingAnchor, constant: -8),
            
            logoutButton.centerYAnchor.constraint(equalTo: usernameLabel.centerYAnchor),
            logoutButton.trailingAnchor.constraint(equalTo: userCardView.trailingAnchor, constant: -12),
            
            statsSummaryLabel.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 8),
            statsSummaryLabel.leadingAnchor.constraint(equalTo: userCardView.leadingAnchor, constant: 12),
            statsSummaryLabel.trailingAnchor.constraint(equalTo: userCardView.trailingAnchor, constant: -12),
            statsSummaryLabel.bottomAnchor.constraint(equalTo: userCardView.bottomAnchor, constant: -12),
            
            historyTitleLabel.topAnchor.constraint(equalTo: userCardView.bottomAnchor, constant: 16),
            historyTitleLabel.leadingAnchor.constraint(equalTo: profileContainerView.leadingAnchor, constant: 4),
            historyTitleLabel.trailingAnchor.constraint(equalTo: profileContainerView.trailingAnchor, constant: -4),
            
            historyTableView.topAnchor.constraint(equalTo: historyTitleLabel.bottomAnchor, constant: 8),
            historyTableView.leadingAnchor.constraint(equalTo: profileContainerView.leadingAnchor),
            historyTableView.trailingAnchor.constraint(equalTo: profileContainerView.trailingAnchor),
            historyTableView.bottomAnchor.constraint(equalTo: profileContainerView.bottomAnchor)
        ])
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
        authSegmentedControl.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
        authActionButton.addTarget(self, action: #selector(authActionTapped), for: .touchUpInside)
        logoutButton.addTarget(self, action: #selector(logoutTapped), for: .touchUpInside)
        serverCheckButton.addTarget(self, action: #selector(checkServerTapped), for: .touchUpInside)
        serverUrlField.addTarget(self, action: #selector(serverUrlChanged), for: .editingChanged)
        
        let tap = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    @objc private func serverUrlChanged() {
        if let newUrl = serverUrlField.text, !newUrl.isEmpty {
            NetworkService.shared.baseURL = newUrl
        }
    }
    
    // MARK: - State Management
    
    private func updateAuthState() {
        let loggedIn = NetworkService.shared.isLoggedIn
        authContainerView.isHidden = loggedIn
        profileContainerView.isHidden = !loggedIn
        
        if loggedIn {
            usernameLabel.text = "Студент: \(NetworkService.shared.currentUsername ?? "Пользователь")"
            loadStats()
        }
    }
    
    // MARK: - Actions
    
    @objc private func backTapped() {
        dismiss(animated: true, completion: nil)
    }
    
    @objc private func segmentChanged() {
        let isLogin = authSegmentedControl.selectedSegmentIndex == 0
        authActionButton.setTitle(isLogin ? "Войти" : "Зарегистрироваться", for: .normal)
    }
    
    @objc private func checkServerTapped() {
        if let newUrl = serverUrlField.text, !newUrl.isEmpty {
            NetworkService.shared.baseURL = newUrl
        }
        checkServerStatus()
    }
    
    private func checkServerStatus() {
        serverStatusLabel.text = "Проверка подключения..."
        serverStatusLabel.textColor = .gray
        
        NetworkService.shared.checkConnection { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success:
                self.serverStatusLabel.text = "🟢 Сервер доступен (\(NetworkService.shared.baseURL))"
                self.serverStatusLabel.textColor = UIColor.systemGreen
            case .failure(let err):
                self.serverStatusLabel.text = "🔴 Ошибка: \(err.localizedDescription)"
                self.serverStatusLabel.textColor = UIColor.systemRed
            }
        }
    }
    
    @objc private func authActionTapped() {
        if let currentUrl = serverUrlField.text, !currentUrl.isEmpty {
            NetworkService.shared.baseURL = currentUrl
        }
        
        guard let username = usernameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !username.isEmpty,
              let password = passwordTextField.text, !password.isEmpty else {
            showAlert(title: "Ошибка", message: "Пожалуйста, заполните логин и пароль")
            return
        }
        
        view.endEditing(true)
        activityIndicator.startAnimating()
        authActionButton.isEnabled = false
        
        let isLogin = authSegmentedControl.selectedSegmentIndex == 0
        if isLogin {
            NetworkService.shared.login(username: username, password: password) { [weak self] result in
                guard let self = self else { return }
                self.activityIndicator.stopAnimating()
                self.authActionButton.isEnabled = true
                
                switch result {
                case .success(let tokenResp):
                    self.usernameTextField.text = ""
                    self.passwordTextField.text = ""
                    self.updateAuthState()
                    self.showAlert(title: "Успешно", message: "Добро пожаловать, \(tokenResp.username)!")
                case .failure(let error):
                    self.showAlert(title: "Ошибка входа", message: error.localizedDescription)
                }
            }
        } else {
            NetworkService.shared.register(username: username, password: password) { [weak self] result in
                guard let self = self else { return }
                self.activityIndicator.stopAnimating()
                self.authActionButton.isEnabled = true
                
                switch result {
                case .success(let tokenResp):
                    self.usernameTextField.text = ""
                    self.passwordTextField.text = ""
                    self.updateAuthState()
                    self.showAlert(title: "Регистрация успешна", message: "Аккаунт создан для \(tokenResp.username)!")
                case .failure(let error):
                    self.showAlert(title: "Ошибка регистрации", message: error.localizedDescription)
                }
            }
        }
    }
    
    @objc private func logoutTapped() {
        let alert = UIAlertController(title: "Выход", message: "Вы уверены, что хотите выйти из профиля?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: "Выйти", style: .destructive) { [weak self] _ in
            NetworkService.shared.logout()
            self?.recentResults.removeAll()
            self?.historyTableView.reloadData()
            self?.updateAuthState()
        })
        present(alert, animated: true)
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
                self.statsSummaryLabel.text = """
                📊 Всего тестов решено: \(stats.total_tests)
                🎯 Точность: \(accuracyPct)% (\(stats.total_score) из \(stats.total_questions) верно)
                📌 Тренажер: \(stats.trainer_tests) | Таблицы: \(stats.truth_table_tests) | Формулы: \(stats.custom_formula_tests)
                """
                self.recentResults = stats.recent_results
                self.historyTableView.reloadData()
            case .failure(let error):
                self.serverStatusLabel.text = "🔴 Ошибка загрузки: \(error.localizedDescription)"
            }
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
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
        cell.textLabel?.font = UIFont.systemFont(ofSize: 13)
        cell.selectionStyle = .none
        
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
