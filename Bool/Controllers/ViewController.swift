import UIKit

class ViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var theoryButton: UIButton!
    @IBOutlet weak var difficultySegmentedControl: UISegmentedControl!
    @IBOutlet weak var startButton: UIButton!
    @IBOutlet weak var truthTableButton: UIButton!
    @IBOutlet weak var customFormulaButton: UIButton!
    @IBOutlet weak var profileButton: UIButton!
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light
        AppFont.style(difficultySegmentedControl, size: 15)
        theoryButton?.layer.cornerRadius = 10
        startButton?.layer.cornerRadius = 10
        truthTableButton?.layer.cornerRadius = 10
        customFormulaButton?.layer.cornerRadius = 10
        profileButton?.layer.cornerRadius = 10
        profileButton?.addTarget(self, action: #selector(profileButtonTapped), for: .touchUpInside)
    }
    
    // MARK: - Navigation

    /// Если пользователь уже вошёл — открываем личный кабинет с историей решений,
    /// иначе — экран входа/регистрации.
    @objc private func profileButtonTapped() {
        let identifier = NetworkService.shared.isLoggedIn ? "showProfile" : "showAuth"
        performSegue(withIdentifier: identifier, sender: self)
    }
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showTrainer" {
            if let trainerVC = segue.destination as? TrainerViewController {
                let selectedIndex = difficultySegmentedControl.selectedSegmentIndex + 1
                trainerVC.selectedDifficulty = Difficulty(rawValue: selectedIndex) ?? .medium
            }
        } else if segue.identifier == "showTruthTable" {
            if let truthTableVC = segue.destination as? TruthTableViewController {
                let selectedIndex = difficultySegmentedControl.selectedSegmentIndex + 1
                truthTableVC.selectedDifficulty = Difficulty(rawValue: selectedIndex) ?? .medium
            }
        }
    }
}
