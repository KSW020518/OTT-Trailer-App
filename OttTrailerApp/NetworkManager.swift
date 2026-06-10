import Foundation

class NetworkManager {
    static let shared = NetworkManager()
    private init() {}
    
    private let apiKey = "6fd0509351d6526a400a777eb2a5dcff"
    
    func fetchTrendingMovies(completion: @escaping ([Movie]?) -> Void) {
        let urlString = "https://api.themoviedb.org/3/trending/movie/week?api_key=\(apiKey)&language=ko-KR"
        
        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error = error {
                print("네트워크 에러: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let data = data else {
                completion(nil)
                return
            }
            
            do {
                let decodedData = try JSONDecoder().decode(TMDBResponse.self, from: data)
                DispatchQueue.main.async {
                    completion(decodedData.results)
                }
            } catch {
                print("JSON 파싱 에러: \(error)")
                completion(nil)
            }
        }.resume()
    }
}
