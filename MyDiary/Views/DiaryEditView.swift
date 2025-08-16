import SwiftUI

struct DiaryEditView: View {
    @State var entry: DiaryEntry
    var onSave: (DiaryEntry) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var payments: [Payment] = []
    @State private var paymentSearch: String = ""
    @State private var localItems: [DiaryPaymentItem] = []
    @State private var newItem = DiaryPaymentItem(category: "食費", amount: 0, description: nil, method: .cash)
    let categories = ["行ったところ", "欲しいもの", "イベント", "思ったこと", "感想", "学んだこと"]
    let expensePresets = ["食費", "交通", "日用品", "住居", "光熱", "通信", "医療", "教育", "娯楽", "その他"]
    var body: some View {
        NavigationStack {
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
                Section(header: Text("支払い明細（当日）"), footer: Text("保存するとこの日記に明細が紐づき、日次・月次集計に反映されます。")) {
            ForEach(localItems) { item in
                        VStack(alignment: .leading) {
                            HStack {
                                Text(item.category)
                                Spacer()
                                Text(Formatters.jpyString(item.amount))
                            }
                            .font(.subheadline)
                            if let desc = item.description, !desc.isEmpty {
                                Text(desc).font(.caption).foregroundColor(.secondary)
                            }
                MethodPill(method: item.method)
                        }
                    }
                    .onDelete { idx in
                        localItems.remove(atOffsets: idx)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Picker("カテゴリー", selection: $newItem.category) {
                            ForEach(expensePresets, id: \.self) { c in
                                Text(c).tag(c)
                            }
                        }
                        HStack {
                            TextField("金額", value: $newItem.amount, formatter: NumberFormatter())
                                .keyboardType(.numberPad)
                            Picker("支払い方法", selection: $newItem.method) {
                                ForEach(PaymentMethod.allCases, id: \.self) { m in
                                    Text(m.displayName).tag(m)
                                }
                            }
                        }
                        TextField("説明（任意）", text: Binding(get: { newItem.description ?? "" }, set: { newItem.description = $0.isEmpty ? nil : $0 }))
                        Button("明細を追加") {
                            guard newItem.amount > 0 else { return }
                            localItems.append(newItem)
                            newItem = DiaryPaymentItem(category: "食費", amount: 0, description: nil, method: .cash)
                        }
                    }
                }
                Section(header: Text("紐付け支払い")) {
                    TextField("支払い検索", text: $paymentSearch)
                    List(filteredPayments, id: \.id) { payment in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(String(payment.category))
                                Text(Formatters.jpyString(payment.amount))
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
            entry.payments = localItems.isEmpty ? nil : localItems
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
        localItems = entry.payments ?? []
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
            ForEach(wishlist, id: \.id) { item in
                let priceText = item.price != nil ? Formatters.jpyString(Double(item.price!)) : ""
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
                    Text(Formatters.jpyString(payment.amount))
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
