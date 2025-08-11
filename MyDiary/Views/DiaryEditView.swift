import SwiftUI

struct DiaryEditView: View {
    @State var entry: DiaryEntry
    var onSave: (DiaryEntry) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var payments: [Payment] = []
    @State private var paymentSearch: String = ""
    let categories = ["行ったところ", "欲しいもの", "イベント", "思ったこと", "感想", "学んだこと"]
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("本文")) {
                    TextField("本文", text: $entry.text)
                }
                Section(header: Text("カテゴリー")) {
                    Picker("カテゴリー", selection: $entry.category) {
                        ForEach(categories, id: \.self) { category in
                            Text(category)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section(header: Text("評価")) {
                    Stepper(value: Binding(get: { entry.rating ?? 0 }, set: { entry.rating = $0 }), in: 0...5) {
                        Text("評価: \(entry.rating ?? 0)")
                    }
                }
                Section(header: Text("紐付け支払い")) {
                    TextField("支払い検索", text: $paymentSearch)
                    List(filteredPayments, id: \.id) { payment in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(String(payment.category))
                                Text(String(format: "%.0f円", payment.amount))
                                    .font(.caption)
                            }
                            Spacer()
                            if isSelected(payment) {
                                Image(systemName: "checkmark.circle.fill").foregroundColor(.blue)
                            } else {
                                Image(systemName: "circle")
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            togglePayment(payment)
                        }
                    }
                    if let wishlist = entry.wishlist, !wishlist.isEmpty {
                        SelectedPaymentsView(wishlist: wishlist)
                    }
                }
            }
            .navigationTitle("日記編集")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        onSave(entry)
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
            }
            .onAppear {
                PaymentService().fetchPayments { result in
                    payments = result
                }
            }
        }
    }

    // DiaryEditView内でfilteredPayments, isSelected, togglePaymentを定義
    var filteredPayments: [Payment] {
        if paymentSearch.isEmpty {
            return payments
        } else {
            let search = paymentSearch
            let filtered = payments.filter { payment in
                let categoryMatch = payment.category.localizedCaseInsensitiveContains(search)
                let amountMatch = String(Int(payment.amount)).contains(search)
                return categoryMatch || amountMatch
            }
            return filtered
        }
    }
    func isSelected(_ payment: Payment) -> Bool {
    guard let wishlist = entry.wishlist else { return false }
    let item = WishItem(name: payment.category, price: payment.amount, plannedDate: payment.date, priority: nil, photoURL: payment.photoURL, link: nil)
    return wishlist.contains(item)
    }
    func togglePayment(_ payment: Payment) {
        let item = WishItem(name: payment.category, price: payment.amount, plannedDate: payment.date, priority: nil, photoURL: payment.photoURL, link: nil)
        if isSelected(payment) {
            if var wishlist = entry.wishlist {
                wishlist.removeAll { $0 == item }
                entry.wishlist = wishlist
            }
        } else {
            if entry.wishlist == nil {
                entry.wishlist = [item]
            } else {
                var wishlist = entry.wishlist ?? []
                wishlist.append(item)
                entry.wishlist = wishlist
            }
        }
    }

// サブビューでListの型推論を簡単にする
}

struct SelectedPaymentsView: View {
    let wishlist: [WishItem]
    var body: some View {
        VStack(alignment: .leading) {
            Text("選択済み支払い:")
            ForEach(wishlist, id: \ .id) { item in
                let priceText = item.price != nil ? String(Int(item.price!)) + "円" : ""
                Text("・" + item.name + " " + priceText)
            }
        }
    }
}

struct PaymentListView: View {
    let payments: [Payment]
    let isSelected: (Payment) -> Bool
    let togglePayment: (Payment) -> Void
    var body: some View {
        List(payments, id: \.id) { payment in
            HStack {
                VStack(alignment: .leading) {
                    Text(String(payment.category))
                    Text(String(format: "%.0f円", payment.amount))
                        .font(.caption)
                }
                Spacer()
                if isSelected(payment) {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(.blue)
                } else {
                    Image(systemName: "circle")
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                togglePayment(payment)
            }
        }
    }
}
