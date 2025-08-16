import SwiftUI

struct HomeView: View {
    @StateObject private var diaryVM = DiaryViewModel()
    @StateObject private var paymentVM = PaymentViewModel()
    @State private var showQuickDiary = false
    @State private var quickDiaryText = ""
    @State private var quickDiaryCategory = "行ったところ"
    let categories = ["行ったところ", "欲しいもの", "イベント", "思ったこと", "感想", "学んだこと"]
    var body: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("今日の日記をクイック作成")
                            .font(.title2.bold())
                        Button(action: { showQuickDiary = true }) {
                            Label("新規日記作成", systemImage: "plus.circle.fill")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                    .appCard()

                    // 最近の日記カード
                    VStack(alignment: .leading, spacing: 12) {
                        Text("最近の日記")
                            .font(.headline)
                        ForEach(diaryVM.entries.prefix(3)) { entry in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(entry.text)
                                    .font(.body)
                                Text(entry.date, style: .date)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(12)
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                    .appCard()

                    // 支出サマリーカード
                    VStack(alignment: .leading, spacing: 12) {
                        Text("支出サマリー")
                            .font(.headline)
                        Text("今月の支出: \(Formatters.jpyString(paymentVM.payments.filter { $0.type == "expense" }.map { $0.amount }.reduce(0, +)))")
                            .font(.title3.bold())
                    }
                    .appCard()
                }
                .padding()
            }
            .background(Color.clear)
            .sheet(isPresented: $showQuickDiary) {
                VStack(spacing: 16) {
                    Text("クイック日記作成")
                        .font(.title2.bold())
                    TextField("本文を入力", text: $quickDiaryText)
                        .textFieldStyle(.roundedBorder)
                    Picker("カテゴリー", selection: $quickDiaryCategory) {
                        ForEach(categories, id: \.self) { category in
                            Text(category)
                        }
                    }
                    .pickerStyle(.segmented)
                    Button("保存") {
                            let entry = DiaryEntry(
                                id: nil,
                                date: Date(),
                                text: quickDiaryText,
                                category: quickDiaryCategory,
                                location: nil,
                                photos: [],
                                rating: nil,
                                tags: [],
                                wishlist: nil,
                                events: nil,
                                feelings: nil,
                                learnings: nil
                            )
                            diaryVM.addEntry(entry)
                            quickDiaryText = ""
                            quickDiaryCategory = categories.first ?? "行ったところ"
                            showQuickDiary = false
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(quickDiaryText.isEmpty)
                        Button("キャンセル") {
                            showQuickDiary = false
                        }
                        .buttonStyle(SecondaryButtonStyle())
                }
                .padding()
            }
            .navigationTitle("ホーム")
            .onAppear {
                diaryVM.fetchEntries()
                paymentVM.fetchPayments()
            }
    }
}
