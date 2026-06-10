import UIKit

// 💡 UITabBarControllerDelegate를 추가하여 탭 전환을 완벽하게 감지합니다.
class ViewController: UIViewController, UIPickerViewDelegate, UIPickerViewDataSource, UITabBarControllerDelegate {

    // 우리가 스토리보드에 만든 부품들과 연결될 아웃렛 변수들
    @IBOutlet weak var posterImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var moviePicker: UIPickerView!
    @IBOutlet weak var overviewTextView: UITextView!
    
    let platforms = ["Netflix 화제작", "Disney+ 추천작", "Tving 핫트렌드"]
    var movieGroup: [String: [Movie]] = [:]
    var currentMovies: [Movie] = []
    
    // 💡 [버그 컷] 현재 피커뷰에서 선택된 영화 객체를 실시간으로 기억할 변수
    var selectedMovie: Movie?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        moviePicker.delegate = self
        moviePicker.dataSource = self
        
        // 💡 탭 바 컨트롤러의 대리자를 본인(self)으로 지정하여 클릭을 즉시 감지합니다.
        self.tabBarController?.delegate = self
        
        // 포스터 모서리 라운딩 처리
        posterImageView.layer.cornerRadius = 12
        posterImageView.clipsToBounds = true
        
        // 데이터 로딩 시작
        loadAPIData()
    }
    
    private func loadAPIData() {
        NetworkManager.shared.fetchTrendingMovies { [weak self] movies in
            guard let self = self, let fetchedMovies = movies else { return }
            
            // 20개의 API 데이터를 3개 플랫폼으로 분배하는 트릭
            self.movieGroup["Netflix 화제작"] = Array(fetchedMovies[0..<6])
            self.movieGroup["Disney+ 추천작"] = Array(fetchedMovies[6..<12])
            self.movieGroup["Tving 핫트렌드"] = Array(fetchedMovies[12..<fetchedMovies.count])
            
            if let firstPlatformMovies = self.movieGroup[self.platforms[0]] {
                self.currentMovies = firstPlatformMovies
                self.moviePicker.reloadAllComponents()
                
                // 💡 첫 로딩 시 가장 첫 번째 영화를 현재 선택된 영화로 즉시 저장
                let firstMovie = self.currentMovies[0]
                self.selectedMovie = firstMovie
                self.updateUI(with: firstMovie)
            }
        }
    }
    
    private func updateUI(with movie: Movie) {
        titleLabel.text = movie.title
        
        // 💡 제목 크기 20, Bold로 안전하게 설정
        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        
        let overviewText = movie.overview.isEmpty ? "제공되는 줄거리가 없습니다." : movie.overview
        overviewTextView.text = overviewText
        
        // 💡 글자 길이에 맞춰 상자 높이가 자동으로 늘어나도록 스크롤 기능 해제
        overviewTextView.isScrollEnabled = false
        
        // 💡 줄거리 폰트 크기 기존 안정적인 15로 유지
        overviewTextView.font = UIFont.systemFont(ofSize: 15, weight: .regular)
        // 💡 [다크모드 수정] 블랙 배경에서 줄거리가 잘 보이도록 밝은 회색으로 변경
        overviewTextView.textColor = UIColor.lightGray
        
        // 💡 영화가 바뀔 때마다 스택뷰한테 높이 새로 계산하라고 갱신 명령
        overviewTextView.invalidateIntrinsicContentSize()
        
        if let posterPath = movie.posterPath {
            let fullImageUrlString = "https://image.tmdb.org/t/p/w500\(posterPath)"
            if let url = URL(string: fullImageUrlString) {
                DispatchQueue.global().async {
                    if let data = try? Data(contentsOf: url) {
                        DispatchQueue.main.async {
                            self.posterImageView.image = UIImage(data: data)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - PickerView Delegate & DataSource
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 2
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return component == 0 ? platforms.count : currentMovies.count
    }
    
    // 💡 블랙 배경에서 피커뷰 글자가 안 보이는 찐빠를 해결하는 무적의 커스텀 라벨 코드
    func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView {
        let pickerLabel = UILabel()
        
        if component == 0 {
            pickerLabel.text = platforms[row]
        } else {
            pickerLabel.text = row < currentMovies.count ? currentMovies[row].title : ""
        }
        
        // 🚨 글자 색상을 흰색(white)으로 강제 고정해서 검은 배경에서도 칼같이 보이게 만듭니다.
        pickerLabel.textColor = UIColor.white
        
        // 💡 피커뷰 글자 크기 화면 안 터지는 안전빵 크기인 16으로 유지
        pickerLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        pickerLabel.textAlignment = .center
        
        return pickerLabel
    }
    
    // 🚨 [여기가 밀림 현상을 해결한 핵심 버그 수정 구역!]
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if component == 0 {
            let selectedPlatform = platforms[row]
            currentMovies = movieGroup[selectedPlatform] ?? []
            pickerView.reloadComponent(1)
            pickerView.selectRow(0, inComponent: 1, animated: true)
            
            if !currentMovies.isEmpty {
                // 💡 플랫폼 변경 시 첫 번째 영화를 "그 즉시" 기억하고 UI 업데이트
                selectedMovie = currentMovies[0]
                updateUI(with: currentMovies[0])
            }
        } else {
            if row < currentMovies.count {
                // 💡 영화를 목록에서 골라 휠을 멈추는 "그 순간 즉시" selectedMovie 변수를 업데이트합니다!
                selectedMovie = currentMovies[row]
                updateUI(with: currentMovies[row])
            }
        }
    }
    
    // MARK: - TabBarController Delegate (최종 연동 핵심)
    // 💡 하단 탭 바에서 버튼을 누르는 순간 호출되어 다음 화면으로 완벽하게 동기화된 제목을 배달합니다.
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        // 이동하려는 목적지 화면이 TrailerViewController 타입이 맞는지 체크
        if let trailerVC = viewController as? TrailerViewController {
            // 방금 피커뷰에서 실시간으로 완벽 저장된 영화 제목을 토스합니다!
            trailerVC.receivedMovieTitle = self.selectedMovie?.title
        }
    }
    
    // 💡 유령 연결(text) 찌꺼기 때문에 앱 튕기는 걸 원천 차단하는 예외 처리
    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        if key == "text" {
            return
        }
        super.setValue(value, forUndefinedKey: key)
    }
}
