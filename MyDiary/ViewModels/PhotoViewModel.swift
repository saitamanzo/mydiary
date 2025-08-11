import Foundation
import Combine

class PhotoViewModel: ObservableObject {
    @Published var photos: [Photo] = []
    private let service = PhotoService()
    private var cancellables = Set<AnyCancellable>()
    
    func uploadPhoto(data: Data, fileName: String) {
        service.uploadPhoto(data: data, fileName: fileName) { [weak self] url in
            // 必要に応じてPhotoモデルをFirestore等に保存
        }
    }
    
    func deletePhoto(fileName: String) {
        service.deletePhoto(fileName: fileName) { [weak self] success in
            // 必要に応じてPhotoモデルをFirestore等から削除
        }
    }
}
