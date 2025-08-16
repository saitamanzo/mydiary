// Firebase Firestore用 日記エントリーモデル
import Foundation

struct DiaryEntry: Identifiable, Codable {
    var id: String?
    var date: Date
    var text: String
    var category: String
    var location: String?
    var photos: [String] // StorageのURL
    var rating: Int?
    var tags: [String]
    var wishlist: [WishItem]?
    var events: [Event]?
    var feelings: [Feeling]?
    var learnings: [Learning]?
    var payments: [DiaryPaymentItem]? // 日記に紐づく当日の支払い明細
}

struct WishItem: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var name: String
    var price: Double?
    var plannedDate: Date?
    var priority: Int?
    var photoURL: String?
    var link: String?
    static func == (lhs: WishItem, rhs: WishItem) -> Bool {
        lhs.name == rhs.name && lhs.price == rhs.price
    }
}

struct Event: Codable {
    var name: String
    var date: Date
    var participants: [String]
    var photoURL: String?
    var comment: String?
    var rating: Int?
}

struct Feeling: Codable {
    var mood: String
    var tags: [String]
    var weather: String?
}

struct Learning: Codable {
    var title: String
    var notes: String
    var referenceURL: String?
    var reviewDate: Date?
}

struct DiaryPaymentItem: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var category: String
    var amount: Double
    var description: String?
    var method: PaymentMethod
}
