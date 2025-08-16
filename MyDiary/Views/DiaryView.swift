import SwiftUI

struct DiaryView: View {
    @StateObject private var diaryVM = DiaryViewModel()
    @State private var selectedCategory: String = "すべて"
    @State private var selectedEntry: DiaryEntry? = nil
    @State private var showDetail = false
    let categories = ["すべて", "行ったところ", "欲しいもの", "イベント", "思ったこと", "感想", "学んだこと"]
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // カテゴリフィルター（チップ）
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(categories, id: \.self) { cat in
                            Chip(text: cat, isSelected: cat == selectedCategory) {
                                selectedCategory = cat
                            }
                        }
                    }
                    .padding(.horizontal, 4)
                }
                .padding(.vertical, 4)

                VStack(spacing: 12) {
                    ForEach(filteredEntries) { entry in
                        Button {
                            selectedEntry = entry
                            showDetail = true
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(entry.text)
                                    .font(.body)
                                HStack {
                                    Image(systemName: "calendar")
                                    Text(entry.date, style: .date)
                                }
                                .font(.caption)
                                .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(AppTheme.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .shadow(color: AppTheme.subtleShadow, radius: 6, x: 0, y: 4)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("日記")
        .onAppear { diaryVM.fetchEntries() }
        .sheet(isPresented: $showDetail) {
            if let entry = selectedEntry { DiaryDetailView(entry: entry) }
        }
    }
    var filteredEntries: [DiaryEntry] {
        if selectedCategory == "すべて" {
            return diaryVM.entries
        } else {
            return diaryVM.entries.filter { $0.category == selectedCategory }
        }
    }
}
