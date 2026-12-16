import UIKit

/// Экран входа и регистрации. Показывается, если пользователь не авторизован.
public class AuthViewController: UIViewController {

    // MARK: - IBOutlets

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!

    @IBOutlet weak var authContainerView: UIView!
    @IBOutlet weak var authSegmentedControl: UISegmentedControl!
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var authActionButton: UIButton!

    @IBOutlet weak var serverCardView: UIView!
    @IBOutlet weak var serverUrlField: UITextField!
    @IBOutlet weak var serverCheckButton: UIButton!
    @IBOutlet weak var serverStatusLabel: UILabel!

    // MARK: - Lifecycle

    public override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light

        styleViews()
        setupActions()
        setupKeyboardAvoidance()

        serverUrlField.text = NetworkService.shared.baseURL
        checkServerStatus()
        updateActionButtonTitle()
    }

    // MARK: - Настройка

    private func styleViews() {
        authContainerView.layer.cornerRadius = 12
        serverCardView.layer.cornerRadius = 10
        authActionButton.layer.cornerRadius = 10
        AppFont.style(authSegmentedControl, size: 15)
    }

    private func setupActions() {
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        authSegmentedControl.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
        authActionButton.addTarget(self, action: #selector(authActionTapped), for: .touchUpInside)
        serverCheckButton.addTarget(self, action: #selector(checkServerTapped), for: .touchUpInside)
        serverUrlField.addTarget(self, action: #selector(serverUrlChanged), for: .editingChanged)
        serverUrlField.delegate = self
        usernameTextField.delegate = self
        passwordTextField.delegate = self

        usernameTextField.returnKeyType = .next
        passwordTextField.returnKeyType = .done

        // Кнопка «Связь» не должна сжиматься, а поле адреса — растягиваться.
        serverCheckButton.setContentHuggingPriority(.required, for: .horizontal)
        serverCheckButton.setContentCompressionResistancePriority(.required, for: .horizontal)

        let tap = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    // MARK: - Клавиатура

    private var serverCardBottomConstraint: NSLayoutConstraint? {
        view.constraints.first { $0.identifier == "serverCardBottom" }
    }

    private var lastKeyboardFrame: CGRect?
    private var lastKeyboardAnimationInfo: [AnyHashable: Any]?

    private func setupKeyboardAvoidance() {
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(keyboardFrameWillChange(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        center.addObserver(self, selector: #selector(keyboardFrameWillChange(_:)), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
        center.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    @objc private func keyboardFrameWillChange(_ notification: Notification) {
        guard let info = notification.userInfo,
              let frameValue = info[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else { return }
        lastKeyboardFrame = frameValue.cgRectValue
        lastKeyboardAnimationInfo = info
        applyKeyboardAvoidance(animated: true)
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        lastKeyboardFrame = nil
        lastKeyboardAnimationInfo = notification.userInfo
        applyKeyboardAvoidance(animated: true)
    }

    /// Поднимает карточку сервера над клавиатурой, только пока редактируется адрес.
    private func applyKeyboardAvoidance(animated: Bool) {
        guard let constraint = serverCardBottomConstraint else { return }

        var desiredConstant: CGFloat = 8
        if serverUrlField.isFirstResponder, let keyboardFrame = lastKeyboardFrame {
            let keyboardFrameInView = view.convert(keyboardFrame, from: nil)
            let safeBottom = view.safeAreaLayoutGuide.layoutFrame.maxY
            let overlap = max(0, safeBottom - keyboardFrameInView.minY)
            desiredConstant = 8 + overlap
        }

        guard abs(constraint.constant - desiredConstant) > 0.5 else { return }
        constraint.constant = desiredConstant

        guard animated, let info = lastKeyboardAnimationInfo else {
            view.layoutIfNeeded()
            return
        }

        let duration = (info[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double) ?? 0.25
        let curveRaw = (info[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt) ?? 7
        let options = UIView.AnimationOptions(rawValue: curveRaw << 16)
        UIView.animate(withDuration: duration, delay: 0, options: [options, .beginFromCurrentState]) {
            self.view.layoutIfNeeded()
        }
    }

    @objc private func serverUrlChanged() {
        if let newUrl = serverUrlField.text, !newUrl.isEmpty {
            NetworkService.shared.baseURL = newUrl
        }
    }

    // MARK: - Actions

    @objc private func backTapped() {
        dismiss(animated: true, completion: nil)
    }

    @objc private func segmentChanged() {
        updateActionButtonTitle()
    }

    private func updateActionButtonTitle() {
        let isLogin = authSegmentedControl.selectedSegmentIndex == 0
        let title = isLogin ? "Войти" : "Зарегистрироваться"

        // В iOS 15+ у кнопки может быть configuration — тогда заголовок
        // меняется через неё, а не через setTitle(_:for:).
        if authActionButton.configuration != nil {
            authActionButton.configuration?.title = title
        } else {
            authActionButton.setTitle(title, for: .normal)
        }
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
                self?.handleAuthResult(result, isRegistration: false)
            }
        } else {
            NetworkService.shared.register(username: username, password: password) { [weak self] result in
                self?.handleAuthResult(result, isRegistration: true)
            }
        }
    }

    private func handleAuthResult(_ result: Result<TokenResponse, NetworkError>, isRegistration: Bool) {
        activityIndicator.stopAnimating()
        authActionButton.isEnabled = true

        switch result {
        case .success:
            usernameTextField.text = ""
            passwordTextField.text = ""
            showProfileScreen()
        case .failure(let error):
            let title = isRegistration ? "Ошибка регистрации" : "Ошибка входа"
            showAlert(title: title, message: error.localizedDescription)
        }
    }

    /// После успешного входа заменяет экран авторизации на личный кабинет.
    private func showProfileScreen() {
        let storyboard = self.storyboard ?? UIStoryboard(name: "Main", bundle: nil)
        let profileVC = storyboard.instantiateViewController(withIdentifier: "ProfileViewController")
        profileVC.modalPresentationStyle = .fullScreen

        guard let presenter = presentingViewController else {
            present(profileVC, animated: true)
            return
        }

        dismiss(animated: false) {
            presenter.present(profileVC, animated: true)
        }
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITextFieldDelegate

extension AuthViewController: UITextFieldDelegate {

    public func textFieldDidBeginEditing(_ textField: UITextField) {
        applyKeyboardAvoidance(animated: true)
    }

    public func textFieldDidEndEditing(_ textField: UITextField) {
        applyKeyboardAvoidance(animated: true)
    }

    public func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === serverUrlField {
            checkServerTapped()
            textField.resignFirstResponder()
        } else if textField === usernameTextField {
            passwordTextField.becomeFirstResponder()
        } else if textField === passwordTextField {
            textField.resignFirstResponder()
            authActionTapped()
        }
        return true
    }
}
