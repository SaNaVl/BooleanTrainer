import XCTest
@testable import Bool

final class TheoryTests: XCTestCase {
    
    func testTheoryJSONDecoding() throws {
        // Загружаем theory.json напрямую из бандла или репозитория
        let repository = TheoryRepository.shared
        XCTAssertFalse(repository.topics.isEmpty, "Список тем теории не должен быть пустым")
        XCTAssertEqual(repository.topics.count, 5, "В теории должно быть ровно 5 основных тем")
        
        let expectedIds = ["intro", "basic_ops", "extra_ops", "laws", "precedence"]
        let actualIds = repository.topics.map { $0.id }
        XCTAssertEqual(actualIds, expectedIds, "Порядок и идентификаторы тем должны строго соблюдаться")
    }
    
    func testTopicsContainValidSections() {
        let topics = TheoryRepository.shared.topics
        
        for topic in topics {
            XCTAssertFalse(topic.title.isEmpty, "Заголовок темы не может быть пустым")
            XCTAssertFalse(topic.subtitle.isEmpty, "Подзаголовок темы не может быть пустым")
            XCTAssertFalse(topic.sections.isEmpty, "В теме '\(topic.title)' должны быть подразделы")
            
            for section in topic.sections {
                XCTAssertFalse(section.heading.isEmpty, "Заголовок подраздела не может быть пустым")
                XCTAssertFalse(section.body.isEmpty, "Тело подраздела не может быть пустым")
            }
        }
    }
    
    func testBasicOperationsTopicHasFormulas() {
        let topics = TheoryRepository.shared.topics
        guard let basicOps = topics.first(where: { $0.id == "basic_ops" }) else {
            XCTFail("Тема базовых операций должна присутствовать")
            return
        }
        
        let formulas = basicOps.sections.compactMap { $0.formula }
        XCTAssertEqual(formulas.count, 3, "Все 3 базовые операции (NOT, AND, OR) должны содержать формулы")
    }
}
