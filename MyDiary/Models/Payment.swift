// Firebase Firestore用 支払い管理モデル
import Foundation
//import FirebaseFirestoreSwift

struct Payment: Identifiable, Codable {
    var id: String?
    var date: Date
    var amount: Double
    var type: String // "income" or "expense"
    var category: String
    var diaryEntryId: String?
    var location: String?
    var photoURL: String?
    var notes: String?
}
