// Firebase Storage用 写真モデル
import Foundation

struct Photo: Identifiable, Codable {
    var id: String
    var url: String
    var tags: [String]
    var diaryEntryId: String?
    var paymentId: String?
    var metadata: [String: String]?
}
