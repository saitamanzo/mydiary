import SwiftUI

struct DiaryView: View {
    @StateObject private var diaryVM = DiaryViewModel()
    @State private var selectedCategory: String = "すべて"
    @State private var selectedEntry: DiaryEntry? = nil
    @State private var showDetail = false
    let categories = ["すべて", "行ったところ", "欲しいもの", "イベント", "思ったこと", "感想", "学んだこと"]
    var body: some View {
        VStack(alignment: .leading) {
            Picker("カテゴリー", selection: $selectedCategory) {
                ForEach(categories, id: \.self) { category in
                    Text(category)
                }
            }
            .pickerStyle(.segmented)
            List(filteredEntries) { entry in
                Button {
                    selectedEntry = entry
                    showDetail = true
                } label: {
                    VStack(alignment: .leading) {
                        Text(entry.text)
                            .font(.body)
                        Text(entry.date, style: .date)
                            .font(.caption)
                    }
                }
            }
        }
        .navigationTitle("日記")
        .onAppear {
            diaryVM.fetchEntries()
        }
        .sheet(isPresented: $showDetail) {
            if let entry = selectedEntry {
                DiaryDetailView(entry: entry)
            }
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
