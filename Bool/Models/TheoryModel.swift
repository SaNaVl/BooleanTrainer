import Foundation

/// Раздел внутри теоретической темы
struct TheorySection: Codable, Equatable {
    let heading: String
    let body: String
    let formula: String?
    let example: String?
}

/// Теоретическая тема
struct TheoryTopic: Codable, Identifiable, Equatable {
    let id: String
    let order: Int
    let title: String
    let subtitle: String
    let sections: [TheorySection]
}

/// Репозиторий для загрузки и предоставления теоретических данных из JSON
class TheoryRepository {
    
    static let shared = TheoryRepository()
    
    private(set) var topics: [TheoryTopic] = []
    
    init() {
        loadTopics()
    }
    
    /// Загружает темы из файла theory.json в бандле приложения
    func loadTopics() {
        guard let url = Bundle.main.url(forResource: "theory", withExtension: "json") else {
            // Если бандл не найден (например, в тестовом окружении), пробуем загрузить по относительному пути
            self.topics = loadFallbackTopics()
            return
        }
        
        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode([TheoryTopic].self, from: data)
            self.topics = decoded.sorted { $0.order < $1.order }
        } catch {
            print("Ошибка декодирования theory.json: \(error)")
            self.topics = loadFallbackTopics()
        }
    }
    
    /// Резервная загрузка на случай непредвиденных сбоев чтения файла
    private func loadFallbackTopics() -> [TheoryTopic] {
        return [
            TheoryTopic(
                id: "intro",
                order: 1,
                title: "Основы булевой алгебры",
                subtitle: "Понятие булевой переменной, константы и функции",
                sections: [
                    TheorySection(
                        heading: "Основы",
                        body: "Булева алгебра работает с двумя значениями: 1 (Истина) и 0 (Ложь).",
                        formula: "B = {0, 1}",
                        example: nil
                    )
                ]
            )
        ]
    }
}
