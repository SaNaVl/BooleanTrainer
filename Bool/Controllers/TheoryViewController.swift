import UIKit

/// Контроллер каталога тем теории
class TheoryViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var exitButton: UIButton!
    
    // MARK: - Свойства
    private var topics: [TheoryTopic] = []
    private var selectedTopic: TheoryTopic?
    
    // MARK: - Жизненный цикл
    
    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light
        view.backgroundColor = .white
        
        exitButton?.layer.cornerRadius = 10
        loadData()
        setupTableView()
    }
    
    private func loadData() {
        topics = TheoryRepository.shared.topics
    }
    
    private func setupTableView() {
        tableView?.delegate = self
        tableView?.dataSource = self
        tableView?.backgroundColor = .white
        tableView?.separatorStyle = .singleLine
        tableView?.rowHeight = 76
    }
    
    // MARK: - IBActions
    
    @IBAction func exitButtonTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }
    
    // MARK: - Навигация
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showTheoryDetail",
           let detailVC = segue.destination as? TheoryDetailViewController {
            detailVC.topic = selectedTopic
        }
    }
}

// MARK: - UITableViewDataSource, UITableViewDelegate

extension TheoryViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return topics.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let identifier = "TheoryTopicCell"
        var cell = tableView.dequeueReusableCell(withIdentifier: identifier)
        if cell == nil {
            cell = UITableViewCell(style: .subtitle, reuseIdentifier: identifier)
        }
        
        let topic = topics[indexPath.row]
        
        cell?.textLabel?.text = topic.title
        cell?.textLabel?.font = AppFont.bold(17)
        cell?.textLabel?.textColor = .black
        cell?.textLabel?.numberOfLines = 1
        cell?.textLabel?.adjustsFontSizeToFitWidth = true
        cell?.textLabel?.minimumScaleFactor = 0.7
        
        cell?.detailTextLabel?.text = topic.subtitle
        cell?.detailTextLabel?.font = AppFont.regular(13)
        cell?.detailTextLabel?.textColor = .systemGray
        cell?.detailTextLabel?.numberOfLines = 2
        
        cell?.accessoryType = .disclosureIndicator
        cell?.backgroundColor = .white
        cell?.selectionStyle = .default
        
        return cell ?? UITableViewCell()
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        selectedTopic = topics[indexPath.row]
        performSegue(withIdentifier: "showTheoryDetail", sender: nil)
    }
}
