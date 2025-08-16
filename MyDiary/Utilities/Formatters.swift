import Foundation

enum Formatters {
    static let jpy: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = "JPY"
        f.locale = Locale(identifier: "ja_JP")
        f.maximumFractionDigits = 0
        return f
    }()

    static func jpyString(_ amount: Double) -> String {
        let number = NSNumber(value: amount)
        return jpy.string(from: number) ?? "¥0"
    }
}
