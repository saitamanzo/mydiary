import SwiftUI
import UIKit

struct PaymentView: View {
    @StateObject private var paymentVM = PaymentViewModel()
    @State private var selectedMonth = Calendar.current.component(.month, from: Date())
    @State private var selectedYear = Calendar.current.component(.year, from: Date())
    @State private var diaryEntries: [DiaryEntry] = []
    @State private var selectedPayment: Payment? = nil
    @State private var showDetail = false
    @State private var filterMethod: PaymentMethod? = nil
    @State private var filterCategory: String = ""
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("支払い管理・収支")
                        .font(.title2.bold())
                    HStack(spacing: 12) {
                        Text("年: \(selectedYear)")
                        Text("月: \(selectedMonth)")
                    }
                }
                .appCard()

                VStack(alignment: .leading, spacing: 8) {
                    Text("月次集計")
                        .font(.headline)
                    HStack {
                        Text("収入: \(Formatters.jpyString(monthlyIncomeIncludingDiary))")
                        Spacer()
                        Text("支出: \(Formatters.jpyString(monthlyExpenseIncludingDiary))")
                    }
                    .font(.title3.bold())
                    HStack(spacing: 8) {
                        Menu {
                            Button("すべて", action: { filterMethod = nil })
                            ForEach(PaymentMethod.allCases, id: \.self) { m in
                                Button(m.displayName, action: { filterMethod = m })
                            }
                        } label: {
                            HStack { Image(systemName: "line.3.horizontal.decrease.circle"); Text(filterMethod?.displayName ?? "方法: すべて") }
                        }
                        TextField("カテゴリーで絞り込み", text: $filterCategory).textFieldStyle(.roundedBorder)
                        Button("CSVエクスポート") { exportCSV() }
                    }
                }
                .appCard()

                VStack(alignment: .leading, spacing: 12) {
                    Text("支払い一覧")
                        .font(.headline)
                    ForEach(filteredMonthlyPayments) { payment in
                        Button {
                            selectedPayment = payment
                            showDetail = true
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(payment.category).font(.body)
                                    Spacer()
                                    Text("\(payment.type == "income" ? "収入" : "支出") \(Formatters.jpyString(payment.amount))")
                                }
                                .font(.subheadline)
                                MethodPill(method: payment.method)
                                Text(payment.date, style: .date)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                if let diaryId = payment.diaryEntryId, let diary = diaryEntries.first(where: { $0.id == diaryId }) {
                                    Divider()
                                    Text("関連日記: \(diary.text.prefix(20))...")
                                        .font(.caption)
                                }
                            }
                            .padding(14)
                            .background(AppTheme.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .shadow(color: AppTheme.subtleShadow, radius: 6, x: 0, y: 4)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .appCard()
            }
            .padding()
        }
        .navigationTitle("支払い管理")
        .sheet(isPresented: $showDetail) {
            if let payment = selectedPayment { PaymentDetailView(payment: payment) }
        }
        .onAppear {
            paymentVM.fetchPayments()
            DiaryService().fetchEntries { entries in
                diaryEntries = entries
            }
        }
    }
    var monthlyPayments: [Payment] {
        paymentVM.payments.filter {
            let comp = Calendar.current.dateComponents([.year, .month], from: $0.date)
            return comp.year == selectedYear && comp.month == selectedMonth
        }
    }
    var filteredMonthlyPayments: [Payment] {
        monthlyPayments.filter { p in
            let methodOk = filterMethod == nil || p.method == filterMethod!
            let catOk = filterCategory.isEmpty || p.category.localizedCaseInsensitiveContains(filterCategory)
            return methodOk && catOk
        }
    }
    var monthlyIncome: Double {
        monthlyPayments.filter { $0.type == "income" }.map { $0.amount }.reduce(0, +)
    }
    var monthlyExpense: Double {
        monthlyPayments.filter { $0.type == "expense" }.map { $0.amount }.reduce(0, +)
    }
    // 日記内明細も月次集計に加味
    var monthlyDiaryItemsTotal: Double {
        let ym = DateComponents(year: selectedYear, month: selectedMonth)
        let cal = Calendar.current
        let filtered = diaryEntries.filter { entry in
            let c = cal.dateComponents([.year, .month], from: entry.date)
            return c.year == ym.year && c.month == ym.month
        }
        return filtered.flatMap { $0.payments ?? [] }.map { $0.amount }.reduce(0, +)
    }
    var monthlyIncomeIncludingDiary: Double { monthlyIncome }
    var monthlyExpenseIncludingDiary: Double { monthlyExpense + monthlyDiaryItemsTotal }

    private func exportCSV() {
        let header = "date,category,amount,type,method,source\n"
        let dateFormatter = ISO8601DateFormatter()
        let rows = filteredMonthlyPayments.map { p in
            let d = dateFormatter.string(from: p.date)
            let line = "\(d),\(p.category),\(Int(p.amount)),\(p.type),\(p.method.displayName),\(p.source ?? "")"
            return line
        }
        let csv = header + rows.joined(separator: "\n")
        // 共有シート経由でエクスポート（iOSで適切に扱えるように）
        let tmpURL = FileManager.default.temporaryDirectory.appendingPathComponent("payments_\(selectedYear)_\(selectedMonth).csv")
        try? csv.data(using: .utf8)?.write(to: tmpURL)
        let av = UIActivityViewController(activityItems: [tmpURL], applicationActivities: nil)
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = scene.windows.first?.rootViewController {
            root.present(av, animated: true)
        }
    }
}
