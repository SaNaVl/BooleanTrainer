import Foundation

// MARK: - Модели данных API

public struct TokenResponse: Codable {
    public let access_token: String
    public let token_type: String
    public let username: String
    public let user_id: Int
}

public struct UserResponse: Codable {
    public let id: Int
    public let username: String
    public let created_at: String
}

public struct TestResultItem: Codable {
    public let id: Int
    public let mode: String
    public let difficulty: String
    public let score: Int
    public let total_questions: Int
    public let accuracy: Double
    public let completed_at: String
    
    public var modeDisplayName: String {
        switch mode {
        case "trainer": return "Тренажер"
        case "truth_table": return "Таблицы истинности"
        case "custom_formula": return "Своя формула"
        default: return mode
        }
    }
    
    public var difficultyDisplayName: String {
        switch difficulty {
        case "easy": return "Легкий"
        case "medium": return "Средний"
        case "hard": return "Сложный"
        case "custom": return "Пользовательский"
        default: return difficulty
        }
    }
}

public struct StatsSummary: Codable {
    public let username: String
    public let total_tests: Int
    public let total_score: Int
    public let total_questions: Int
    public let overall_accuracy: Double
    public let trainer_tests: Int
    public let truth_table_tests: Int
    public let custom_formula_tests: Int
    public let recent_results: [TestResultItem]
}

public enum NetworkError: LocalizedError {
    case invalidURL
    case serverError(String)
    case unauthorized
    case decodingError
    case noData
    case connectionFailed
    
    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Неверный адрес сервера"
        case .serverError(let message):
            return message
        case .unauthorized:
            return "Требуется авторизация или неверный логин/пароль"
        case .decodingError:
            return "Ошибка обработки ответа сервера"
        case .noData:
            return "Сервер не вернул данных"
        case .connectionFailed:
            return "Не удалось связаться с сервером. Проверьте адрес и запущен ли сервер."
        }
    }
}

// MARK: - Сервис сетевого взаимодействия

public class NetworkService {
    
    public static let shared = NetworkService()
    
    private let session: URLSession
    
    private let keyToken = "bool_auth_token"
    private let keyUsername = "bool_current_username"
    private let keyBaseURL = "bool_server_base_url"
    
    #if targetEnvironment(simulator)
    private let defaultHost = "http://127.0.0.1:8000"
    #else
    private let defaultHost = "http://192.168.0.101:8000"
    #endif
    
    public init(session: URLSession = .shared) {
        self.session = session
    }
    
    // MARK: - Настройки сервера и авторизации
    
    public var baseURL: String {
        get {
            if let saved = UserDefaults.standard.string(forKey: keyBaseURL), !saved.isEmpty {
                #if !targetEnvironment(simulator)
                // На реальном устройстве 127.0.0.1 указывает на сам телефон, заменяем на IP Mac
                if saved.contains("127.0.0.1") || saved.contains("localhost") {
                    return defaultHost
                }
                #endif
                return saved
            }
            return defaultHost
        }
        set {
            var url = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if url.hasSuffix("/") {
                url = String(url.dropLast())
            }
            if !url.hasPrefix("http://") && !url.hasPrefix("https://") {
                url = "http://" + url
            }
            UserDefaults.standard.set(url, forKey: keyBaseURL)
        }
    }
    
    public var authToken: String? {
        get {
            return UserDefaults.standard.string(forKey: keyToken)
        }
        set {
            if let token = newValue {
                UserDefaults.standard.set(token, forKey: keyToken)
            } else {
                UserDefaults.standard.removeObject(forKey: keyToken)
            }
        }
    }
    
    public var currentUsername: String? {
        get {
            return UserDefaults.standard.string(forKey: keyUsername)
        }
        set {
            if let username = newValue {
                UserDefaults.standard.set(username, forKey: keyUsername)
            } else {
                UserDefaults.standard.removeObject(forKey: keyUsername)
            }
        }
    }
    
    public var isLoggedIn: Bool {
        guard let token = authToken, !token.isEmpty else { return false }
        return true
    }
    
    public func logout() {
        authToken = nil
        currentUsername = nil
    }
    
    // MARK: - Проверка связи
    
    public func checkConnection(completion: @escaping (Result<Bool, NetworkError>) -> Void) {
        guard let url = URL(string: "\(baseURL)/") else {
            completion(.failure(.invalidURL))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 4.0
        
        session.dataTask(with: request) { _, response, error in
            DispatchQueue.main.async {
                if let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) {
                    completion(.success(true))
                } else {
                    completion(.failure(.connectionFailed))
                }
            }
        }.resume()
    }
    
    // MARK: - Авторизация
    
    public func register(username: String, password: String, completion: @escaping (Result<TokenResponse, NetworkError>) -> Void) {
        guard let url = URL(string: "\(baseURL)/api/register") else {
            completion(.failure(.invalidURL))
            return
        }
        
        let body: [String: Any] = [
            "username": username.trimmingCharacters(in: .whitespacesAndNewlines),
            "password": password
        ]
        
        performRequest(url: url, method: "POST", body: body, requiresAuth: false) { (result: Result<TokenResponse, NetworkError>) in
            if case .success(let tokenResp) = result {
                self.authToken = tokenResp.access_token
                self.currentUsername = tokenResp.username
            }
            completion(result)
        }
    }
    
    public func login(username: String, password: String, completion: @escaping (Result<TokenResponse, NetworkError>) -> Void) {
        guard let url = URL(string: "\(baseURL)/api/login") else {
            completion(.failure(.invalidURL))
            return
        }
        
        let body: [String: Any] = [
            "username": username.trimmingCharacters(in: .whitespacesAndNewlines),
            "password": password
        ]
        
        performRequest(url: url, method: "POST", body: body, requiresAuth: false) { (result: Result<TokenResponse, NetworkError>) in
            if case .success(let tokenResp) = result {
                self.authToken = tokenResp.access_token
                self.currentUsername = tokenResp.username
            }
            completion(result)
        }
    }
    
    // MARK: - Результаты и статистика
    
    public func sendResult(
        mode: String,
        difficulty: String,
        score: Int,
        totalQuestions: Int,
        completion: ((Result<TestResultItem, NetworkError>) -> Void)? = nil
    ) {
        guard isLoggedIn else {
            completion?(.failure(.unauthorized))
            return
        }
        
        guard let url = URL(string: "\(baseURL)/api/results") else {
            completion?(.failure(.invalidURL))
            return
        }
        
        let body: [String: Any] = [
            "mode": mode,
            "difficulty": difficulty,
            "score": score,
            "total_questions": totalQuestions
        ]
        
        performRequest(url: url, method: "POST", body: body, requiresAuth: true, completion: completion ?? { _ in })
    }
    
    public func fetchStats(completion: @escaping (Result<StatsSummary, NetworkError>) -> Void) {
        guard isLoggedIn else {
            completion(.failure(.unauthorized))
            return
        }
        
        guard let url = URL(string: "\(baseURL)/api/stats/summary") else {
            completion(.failure(.invalidURL))
            return
        }
        
        performRequest(url: url, method: "GET", body: nil, requiresAuth: true, completion: completion)
    }
    
    public func fetchMyResults(limit: Int = 50, completion: @escaping (Result<[TestResultItem], NetworkError>) -> Void) {
        guard isLoggedIn else {
            completion(.failure(.unauthorized))
            return
        }
        
        guard let url = URL(string: "\(baseURL)/api/results/my?limit=\(limit)") else {
            completion(.failure(.invalidURL))
            return
        }
        
        performRequest(url: url, method: "GET", body: nil, requiresAuth: true, completion: completion)
    }
    
    // MARK: - Вспомогательный метод выполнения запроса
    
    private func performRequest<T: Decodable>(
        url: URL,
        method: String,
        body: [String: Any]?,
        requiresAuth: Bool,
        completion: @escaping (Result<T, NetworkError>) -> Void
    ) {
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 8.0
        
        if requiresAuth {
            guard let token = authToken else {
                DispatchQueue.main.async { completion(.failure(.unauthorized)) }
                return
            }
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        if let body = body {
            do {
                request.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])
            } catch {
                DispatchQueue.main.async { completion(.failure(.decodingError)) }
                return
            }
        }
        
        session.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if error != nil {
                    completion(.failure(.connectionFailed))
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    completion(.failure(.connectionFailed))
                    return
                }
                
                if httpResponse.statusCode == 401 {
                    completion(.failure(.unauthorized))
                    return
                }
                
                guard let data = data else {
                    completion(.failure(.noData))
                    return
                }
                
                if !(200...299).contains(httpResponse.statusCode) {
                    // Пытаемся извлечь detail из JSON ошибки
                    if let errorObj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let detail = errorObj["detail"] as? String {
                        completion(.failure(.serverError(detail)))
                    } else {
                        completion(.failure(.serverError("Код ошибки сервера: \(httpResponse.statusCode)")))
                    }
                    return
                }
                
                do {
                    let decoder = JSONDecoder()
                    let result = try decoder.decode(T.self, from: data)
                    completion(.success(result))
                } catch {
                    completion(.failure(.decodingError))
                }
            }
        }.resume()
    }
}
