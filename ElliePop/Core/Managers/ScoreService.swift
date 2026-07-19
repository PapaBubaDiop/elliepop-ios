import Foundation

final class ScoreService {
    
    static let shared = ScoreService()
    
    private init() {}
    
    func saveResult(
        userId: String,
        score: Int,
        bonuses: Int,
        stars: Int,
        passedLevels: Int,
        completion: ((Result<Data, Error>) -> Void)? = nil
    ) {
        guard let url = makeSaveURL(
            userId: userId,
            score: score,
            bonuses: bonuses,
            stars: stars,
            passedLevels: passedLevels
        ) else {
            let error = NSError(
                domain: "ScoreService",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Bad save_score URL"]
            )
            completion?(.failure(error))
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error {
                DispatchQueue.main.async {
                    completion?(.failure(error))
                }
                return
            }
            
            guard let data else {
                let error = NSError(
                    domain: "ScoreService",
                    code: -2,
                    userInfo: [NSLocalizedDescriptionKey: "No data received from server"]
                )
                DispatchQueue.main.async {
                    completion?(.failure(error))
                }
                return
            }
            
            DispatchQueue.main.async {
                completion?(.success(data))
            }
        }.resume()
    }
    
    private func makeSaveURL(
        userId: String,
        score: Int,
        bonuses: Int,
        stars: Int,
        passedLevels: Int
    ) -> URL? {
        var comps = URLComponents()
        comps.scheme = "https"
        comps.host = "bashurov.net"
        comps.path = "/elliepop/api/save_score.php"
        comps.queryItems = [
            .init(name: "userid", value: userId),
            .init(name: "score", value: String(score)),
            .init(name: "bonuses", value: String(bonuses)),
            .init(name: "level", value: String(passedLevels)),
            .init(name: "rate", value: String(stars))
        ]
        return comps.url
    }
}
