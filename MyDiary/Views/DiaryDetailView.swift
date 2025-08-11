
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
                Text(entry.text)
                    .font(.title2)
                HStack {
                    Text(entry.category)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(entry.date, style: .date)
                        .font(.caption)
                }

                if !entry.photos.isEmpty {
                    ScrollView(.horizontal) {
                        HStack {
                            ForEach(entry.photos, id: \.self) { urlStr in
                                if let url = URL(string: urlStr) {
                                    AsyncImage(url: url) { image in
                                        image.resizable().scaledToFit().frame(height: 120)
                                    } placeholder: {
                                        ProgressView()
                                    }
                                }
                            }
                        }
                    }
                }

                if let location = entry.location {
                    SimpleMapView(address: location)
                        .frame(height: 180)
                }

                if let rating = entry.rating {
                    HStack {
                        Text("評価:")
                        ForEach(1...5, id: \.self) { i in
                            Image(systemName: i <= rating ? "star.fill" : "star")
                                .foregroundColor(.yellow)
                        }
                    }
                }

                if !entry.tags.isEmpty {
                    HStack {
                        Text("タグ:")
                        ForEach(entry.tags, id: \.self) { tag in
                            Text(tag).padding(4).background(Color.gray.opacity(0.2)).cornerRadius(4)
                        }
                    }
                }

                if let payments = entry.wishlist {
                    Divider()
                    Text("関連支払い")
                        .font(.headline)
                    ForEach(payments, id: \.name) { item in
                        Text("\(item.name) - \(item.price ?? 0)円")
                    }
                }

                HStack {
                    Button("編集") {
                        showEditSheet = true
                    }
                    Button("削除") {
                        showDeleteAlert = true
                    }
                    .foregroundColor(.red)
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
                DiaryService().updateEntry(updated) { _ in
                    entry = updated
                }
            }
        }
    }
}

struct SimpleMapView: View {
    let address: String
    var body: some View {
        VStack(alignment: .leading) {
            Text("場所: ")
                .font(.headline)
            Text(address)
                .font(.subheadline)
                .foregroundColor(.blue)
        }
        .padding()
    }
}

struct IdentifiablePointAnnotation: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let title: String?
}
