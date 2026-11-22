import XCTest
@testable import Bool

final class NetworkServiceTests: XCTestCase {

    override func setUp() {
        super.setUp()
        // Сбрасываем сохраненные тестовые данные
        NetworkService.shared.logout()
    }
    
    override func tearDown() {
        NetworkService.shared.logout()
        super.tearDown()
    }

    func testTokenResponseDecoding() throws {
        let json = """
        {
            "access_token": "mock-jwt-token-xyz",
            "token_type": "bearer",
            "username": "karina_vsu",
            "user_id": 42
        }
        """.data(using: .utf8)!
        
        let response = try JSONDecoder().decode(TokenResponse.self, from: json)
        XCTAssertEqual(response.access_token, "mock-jwt-token-xyz")
        XCTAssertEqual(response.token_type, "bearer")
        XCTAssertEqual(response.username, "karina_vsu")
        XCTAssertEqual(response.user_id, 42)
    }

    func testTestResultItemDisplayName() {
        let item1 = TestResultItem(
            id: 1,
            mode: "trainer",
            difficulty: "medium",
            score: 10,
            total_questions: 12,
            accuracy: 0.833,
            completed_at: "2026-11-22T16:00:00"
        )
        XCTAssertEqual(item1.modeDisplayName, "Тренажер")
        XCTAssertEqual(item1.difficultyDisplayName, "Средний")
        
        let item2 = TestResultItem(
            id: 2,
            mode: "truth_table",
            difficulty: "easy",
            score: 8,
            total_questions: 8,
            accuracy: 1.0,
            completed_at: "2026-11-22T16:10:00"
        )
        XCTAssertEqual(item2.modeDisplayName, "Таблицы истинности")
        XCTAssertEqual(item2.difficultyDisplayName, "Легкий")
        
        let item3 = TestResultItem(
            id: 3,
            mode: "custom_formula",
            difficulty: "custom",
            score: 4,
            total_questions: 4,
            accuracy: 1.0,
            completed_at: "2026-11-22T16:20:00"
        )
        XCTAssertEqual(item3.modeDisplayName, "Своя формула")
        XCTAssertEqual(item3.difficultyDisplayName, "Пользовательский")
    }

    func testStatsSummaryDecoding() throws {
        let json = """
        {
            "username": "student_karina",
            "total_tests": 5,
            "total_score": 45,
            "total_questions": 50,
            "overall_accuracy": 0.9,
            "trainer_tests": 3,
            "truth_table_tests": 1,
            "custom_formula_tests": 1,
            "recent_results": [
                {
                    "id": 10,
                    "mode": "trainer",
                    "difficulty": "hard",
                    "score": 10,
                    "total_questions": 10,
                    "accuracy": 1.0,
                    "completed_at": "2026-11-22T12:00:00"
                }
            ]
        }
        """.data(using: .utf8)!
        
        let stats = try JSONDecoder().decode(StatsSummary.self, from: json)
        XCTAssertEqual(stats.username, "student_karina")
        XCTAssertEqual(stats.total_tests, 5)
        XCTAssertEqual(stats.overall_accuracy, 0.9)
        XCTAssertEqual(stats.recent_results.count, 1)
        XCTAssertEqual(stats.recent_results.first?.modeDisplayName, "Тренажер")
    }

    func testNetworkErrorDescriptions() {
        let err1 = NetworkError.invalidURL
        XCTAssertNotNil(err1.errorDescription)
        
        let err2 = NetworkError.unauthorized
        XCTAssertTrue(err2.errorDescription?.contains("авторизация") == true)
        
        let err3 = NetworkError.serverError("Внутренняя ошибка")
        XCTAssertEqual(err3.errorDescription, "Внутренняя ошибка")
    }

    func testBaseURLNormalization() {
        let service = NetworkService.shared
        
        service.baseURL = "http://192.168.1.100:8000/"
        XCTAssertEqual(service.baseURL, "http://192.168.1.100:8000")
        
        service.baseURL = "192.168.1.105:8000"
        XCTAssertEqual(service.baseURL, "http://192.168.1.105:8000")
        
        // Restore default
        service.baseURL = "http://192.168.0.101:8000"
        XCTAssertEqual(service.baseURL, "http://192.168.0.101:8000")
    }

    func testAuthPersistence() {
        let service = NetworkService.shared
        XCTAssertFalse(service.isLoggedIn)
        
        service.authToken = "dummy-token-12345"
        service.currentUsername = "test_user"
        XCTAssertTrue(service.isLoggedIn)
        XCTAssertEqual(service.currentUsername, "test_user")
        
        service.logout()
        XCTAssertFalse(service.isLoggedIn)
        XCTAssertNil(service.authToken)
        XCTAssertNil(service.currentUsername)
    }
}
