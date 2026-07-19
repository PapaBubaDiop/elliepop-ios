import Foundation

final class UserManager {
    
    static let shared = UserManager()
    private init() {}
    
    // MARK: - Keys
    
    private let userIdKey = "ellie.userId"
    private let userNameKey = "ellie.userName"
    private let globalBestScoreKey = "ellie.globalBestScore"
    private let localBestScoreKey = "ellie.localBestScore"
    private let globalTodayBestScoreKey = "ellie.globalTodayBestScore"
    
    // MARK: - Stored
    
    var userId: String {
        get { UserDefaults.standard.string(forKey: userIdKey) ?? "0" }
        set { UserDefaults.standard.set(newValue, forKey: userIdKey) }
    }
    
    var userName: String {
        get { UserDefaults.standard.string(forKey: userNameKey) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: userNameKey) }
    }
    
    var globalBestScore: Int {
        get { UserDefaults.standard.integer(forKey: globalBestScoreKey) }
        set { UserDefaults.standard.set(newValue, forKey: globalBestScoreKey) }
    }
    
    var localBestScore: Int {
        get { UserDefaults.standard.integer(forKey: localBestScoreKey) }
        set { UserDefaults.standard.set(newValue, forKey: localBestScoreKey) }
    }
    
    var globalTodayBestScore: Int {
        get { UserDefaults.standard.integer(forKey: globalTodayBestScoreKey) }
        set { UserDefaults.standard.set(newValue, forKey: globalTodayBestScoreKey) }
    }
    
    // MARK: - Model
    
    struct UserResponse: Decodable {
        let userId: String
        let userName: String
        let globalBestScore: Int
        let globalTodayBestScore: Int
        
        enum CodingKeys: String, CodingKey {
            case userId
            case userName
            case globalBestScore
            case globalTodayBestScore
        }
        
        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            if let intValue = try? container.decode(Int.self, forKey: .userId) {
                self.userId = String(intValue)
            } else if let stringValue = try? container.decode(String.self, forKey: .userId) {
                self.userId = stringValue
            } else {
                throw DecodingError.dataCorruptedError(
                    forKey: .userId,
                    in: container,
                    debugDescription: "userId decode failed"
                )
            }
            
            self.userName = (try? container.decode(String.self, forKey: .userName)) ?? ""
            
            func decodeInt(_ key: CodingKeys) -> Int {
                if let intValue = try? container.decode(Int.self, forKey: key) {
                    return intValue
                }
                if let str = try? container.decode(String.self, forKey: key),
                   let intValue = Int(str) {
                    return intValue
                }
                return 0
            }
            
            self.globalBestScore = decodeInt(.globalBestScore)
            self.globalTodayBestScore = decodeInt(.globalTodayBestScore)
        }
    }
    
    // MARK: - API
    
    func fetchUser(completion: @escaping (Bool) -> Void) {
        
        var comps = URLComponents()
        comps.scheme = "https"
        comps.host = "bashurov.net"
        comps.path = "/elliepop/api/user.php"
        comps.queryItems = [
            .init(name: "userid", value: userId),
            .init(name: "platform", value: "iOS")
        ]
        
        guard let url = comps.url else {
            completion(false)
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            
            if let error {
                print("UserManager error:", error.localizedDescription)
                DispatchQueue.main.async { completion(false) }
                return
            }
            
            guard let data else {
                DispatchQueue.main.async { completion(false) }
                return
            }
            
            do {
                let decoded = try JSONDecoder().decode(UserResponse.self, from: data)
                print("code --->", decoded)
                self.userId = decoded.userId
                self.userName = decoded.userName
                self.globalBestScore = decoded.globalBestScore
                self.globalTodayBestScore = decoded.globalTodayBestScore
                
                DispatchQueue.main.async {
                    completion(true)
                }
                
            } catch {
                let text = String(data: data, encoding: .utf8) ?? "bad json"
                print("Decode error:", text)
                DispatchQueue.main.async { completion(false) }
            }
            
        }.resume()
    }
    
    func refreshFromServer(_ completion: ((Bool) -> Void)? = nil) {
        fetchUser { success in
            completion?(success)
        }
    }
}
