// Firebase Firestore用 支払い管理モデル
import Foundation

enum PaymentMethod: String, Codable, CaseIterable {
    case cash
    case card
    case rakutenPay
    case payPay
    case suica
    case other

    var displayName: String {
        switch self {
        case .cash: return "げんきん"
        case .card: return "カード"
        case .rakutenPay: return "楽天ペイ"
        case .payPay: return "PayPay"
        case .suica: return "Suica"
        case .other: return "その他"
        }
    }

    var iconName: String {
        switch self {
        case .cash: return "banknote"
        case .card: return "creditcard"
        case .rakutenPay: return "qrcode.viewfinder"
        case .payPay: return "qrcode"
        case .suica: return "tram.fill"
        case .other: return "circle"
        }
    }

    var colorHex: String {
        switch self {
        case .cash: return "#2ecc71"
        case .card: return "#3498db"
        case .rakutenPay: return "#c0392b"
        case .payPay: return "#e74c3c"
        case .suica: return "#27ae60"
        case .other: return "#7f8c8d"
        }
    }
}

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
    var method: PaymentMethod = .other
    var detail: String? = nil
    var source: String? = nil // 例: "diaryEmbedded"
}
