import SwiftUI

struct PaymentView: View {
    @StateObject private var paymentVM = PaymentViewModel()
    @State private var selectedMonth = Calendar.current.component(.month, from: Date())
    @State private var selectedYear = Calendar.current.component(.year, from: Date())
    @State private var diaryEntries: [DiaryEntry] = []
    @State private var selectedPayment: Payment? = nil
    @State private var showDetail = false
    var body: some View {
        VStack(alignment: .leading) {
            Text("支払い管理・収支グラフ")
                .font(.headline)
            HStack {
                Text("年: \(selectedYear)")
                Text("月: \(selectedMonth)")
            }
            Divider()
            Text("月次集計")
                .font(.subheadline)
            Text("収入: \(monthlyIncome, specifier: "%.0f") 円")
            Text("支出: \(monthlyExpense, specifier: "%.0f") 円")
            Divider()
            Text("支払い一覧")
                .font(.subheadline)
            List(monthlyPayments) { payment in
                Button {
                    selectedPayment = payment
                    showDetail = true
                } label: {
                    VStack(alignment: .leading) {
                        Text(payment.category)
                            .font(.body)
                        Text("\(payment.type == "income" ? "収入" : "支出") \(payment.amount, specifier: "%.0f") 円")
                            .font(.caption)
                        Text(payment.date, style: .date)
                            .font(.caption2)
                        if let diaryId = payment.diaryEntryId, let diary = diaryEntries.first(where: { $0.id == diaryId }) {
                            Divider()
                            Text("関連日記: \(diary.text.prefix(20))...")
                                .font(.caption)
                        }
                    }
                }
            }
            .sheet(isPresented: $showDetail) {
                if let payment = selectedPayment {
                    PaymentDetailView(payment: payment)
                }
            }
        }
        .padding()
        .navigationTitle("支払い管理")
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
    var monthlyIncome: Double {
        monthlyPayments.filter { $0.type == "income" }.map { $0.amount }.reduce(0, +)
    }
    var monthlyExpense: Double {
        monthlyPayments.filter { $0.type == "expense" }.map { $0.amount }.reduce(0, +)
    }
}
