import Foundation
import FirebaseStorage

class PhotoService {
    private let storage = Storage.storage()
    private let folder = "photos"
    
    func uploadPhoto(data: Data, fileName: String, completion: @escaping (String?) -> Void) {
        let ref = storage.reference().child("\(folder)/\(fileName)")
        ref.putData(data, metadata: nil) { metadata, error in
            guard error == nil else {
                completion(nil)
                return
            }
            ref.downloadURL { url, error in
                completion(url?.absoluteString)
            }
        }
    }
    
    func deletePhoto(fileName: String, completion: @escaping (Bool) -> Void) {
        let ref = storage.reference().child("\(folder)/\(fileName)")
        ref.delete { error in
            completion(error == nil)
        }
    }
}
