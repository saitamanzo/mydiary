
import SwiftUI
import MapKit

struct DiaryDetailView: View {
    @State var entry: DiaryEntry
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteAlert = false
    @State private var showEditSheet = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(entry.text)
                        .font(.title2).bold()
                    HStack {
                        Text(entry.category)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(entry.date, style: .date)
                            .font(.caption)
                    }
                }
                .appCard()

                if !entry.photos.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("写真")
                            .font(.headline)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(entry.photos, id: \.self) { urlStr in
                                    if let url = URL(string: urlStr) {
                                        AsyncImage(url: url) { image in
                                            image.resizable().scaledToFill().frame(width: 180, height: 120).clipped().cornerRadius(10)
                                        } placeholder: {
                                            ZStack { ProgressView() }.frame(width: 180, height: 120).background(Color.secondary.opacity(0.08)).cornerRadius(10)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .appCard()
                }

                if let location = entry.location {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("場所")
                            .font(.headline)
                        SimpleMapView(address: location)
                            .frame(height: 180)
                    }
                    .appCard()
                }

                if let rating = entry.rating {
                    HStack(spacing: 6) {
                        Text("評価:")
                        ForEach(1...5, id: \.self) { i in
                            Image(systemName: i <= rating ? "star.fill" : "star")
                                .foregroundColor(.yellow)
                        }
                    }
                    .appCard()
                }

                if !entry.tags.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("タグ")
                            .font(.headline)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(entry.tags, id: \.self) { tag in
                                    Chip(text: tag)
                                }
                            }
                        }
                    }
                    .appCard()
                }

                if let payments = entry.wishlist {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("関連支払い")
                            .font(.headline)
                        ForEach(payments, id: \.name) { item in
                            HStack {
                                Text(item.name)
                                Spacer()
                                Text(Formatters.jpyString(Double(item.price ?? 0)))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 6)
                        }
                    }
                    .appCard()
                }

                if let items = entry.payments, !items.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        let total = items.map { $0.amount }.reduce(0, +)
            Text("当日の支払い合計: \(Formatters.jpyString(total))")
                            .font(.headline)
                        ForEach(items) { i in
                            HStack {
                                Text(i.category)
                                Spacer()
                Text(Formatters.jpyString(i.amount))
                            }
                            .font(.subheadline)
                            if let desc = i.description, !desc.isEmpty {
                                Text(desc).font(.caption).foregroundColor(.secondary)
                            }
                            MethodPill(method: i.method)
                            Divider()
                        }
                    }
                    .appCard()
                }

                HStack(spacing: 12) {
                    Button("編集") { showEditSheet = true }
                        .buttonStyle(SecondaryButtonStyle())
                    Button("削除") { showDeleteAlert = true }
                        .buttonStyle(PrimaryButtonStyle())
                }
            }
            .padding()
        }
        .navigationTitle("日記詳細")
        .alert("本当に削除しますか？", isPresented: $showDeleteAlert) {
            Button("削除", role: .destructive) {
                DiaryService().deleteEntry(entry) { _ in
                    dismiss()
                }
            }
            Button("キャンセル", role: .cancel) {}
        }
        .sheet(isPresented: $showEditSheet) {
            DiaryEditView(entry: entry) { updated in
                DiaryService().updateEntry(updated) { success, _ in
                    if success {
                        entry = updated
                    }
                }
            }
        }
    }
}

struct SimpleMapView: View {
    let address: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(address)
                .font(.subheadline)
                .foregroundColor(.blue)
        }
        .padding(.vertical, 4)
    }
}

struct IdentifiablePointAnnotation: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let title: String?
}
