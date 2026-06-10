import UIKit
import WebKit

class TrailerViewController: UIViewController {

    @IBOutlet weak var trailerWebView: WKWebView!
    
    // 💡 홈 화면(ViewController)의 `trailerVC.receivedMovieTitle`과 토크가 맞아야 합니다!
    var receivedMovieTitle: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // 🚨 홈에서 넘겨받은 제목이 확실하게 들어가도록 세팅합니다.
        // 만약 데이터가 정말 비어있다면, 탭 바를 통해 직접 홈 화면의 변수를 한 번 더 긁어옵니다.
        var movieTitle = receivedMovieTitle
        
        if movieTitle == nil {
            if let tabBar = self.tabBarController,
               let homeVC = tabBar.viewControllers?.first as? ViewController {
                movieTitle = homeVC.selectedMovie?.title
            }
        }
        
        // 최종적으로 구한 진짜 영화 제목(예: 마이클)으로 검색을 때립니다!
        let finalTitle = movieTitle ?? "마이클"
        playDirectMovieTrailer(title: finalTitle)
    }
    
    private func playDirectMovieTrailer(title: String) {
        // 영화 제목 뒤에 "예고편"을 붙여 유튜브 모바일 검색 결과로 직행
        let searchQuery = "\(title) 예고편"
        guard let encodedQuery = searchQuery.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else { return }
        
        let youtubeURLString = "https://m.youtube.com/results?search_query=\(encodedQuery)"
        guard let url = URL(string: youtubeURLString) else { return }
        let request = URLRequest(url: url)
        
        // 유튜브 억까 방지 신분증 위장
        trailerWebView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 14_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/14.1 Mobile/15E148 Safari/604.1"
        
        // 🛠️ 에러 나던 미공개 API 한 줄은 지우고, 확실하게 작동하는 인라인 재생 설정만 남겼습니다!
        let webConfiguration = trailerWebView.configuration
        webConfiguration.allowsInlineMediaPlayback = true
        webConfiguration.mediaTypesRequiringUserActionForPlayback = []
        
        trailerWebView.load(request)
    }
}
