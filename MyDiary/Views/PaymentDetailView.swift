import SwiftUI

struct PaymentDetailView: View {
    let payment: Payment
    @State private var relatedDiary: DiaryEntry? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(payment.category)
                .font(.title2)
            Text(payment.type == "income" ? "収入" : "支出")
                .font(.headline)
            Text("金額: \(Formatters.jpyString(payment.amount))")
            Text(payment.date, style: .date)
                .font(.caption)
            if let notes = payment.notes {
                Text("メモ: \(notes)")
            }
            if let photoURL = payment.photoURL, let url = URL(string: photoURL) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFit().frame(height: 120)
                } placeholder: {
                    ProgressView()
                }
            }
            Divider()
            if let diary = relatedDiary {
                Text("関連日記")
                    .font(.headline)
                Text(diary.text)
                    .font(.body)
                Text(diary.date, style: .date)
                    .font(.caption)
            }
        }
        .padding()
        .navigationTitle("支払い詳細")
        .onAppear {
            if let diaryId = payment.diaryEntryId {
                DiaryService().fetchEntries { entries in
                    relatedDiary = entries.first(where: { $0.id == diaryId })
                }
            }
        }
    }
}
